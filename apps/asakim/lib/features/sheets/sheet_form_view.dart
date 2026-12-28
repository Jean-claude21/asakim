import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/adapt/field_panel.dart';
import 'package:asakim/features/sheets/field_editor.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class SheetFormViewModel extends LedgerModel {
  SheetFormViewModel(this.business, this.typeKey, this.id) : super(locator<LedgerService>()) {
    final r = ledger.notebook.find(id);
    if (r != null) {
      title = Sheet(r).title;
      values = {...Sheet(r).fields};
      details = type.fields.any((f) => f.more && values[f.key] != null);
    }
    box = ledger.boxes(business).firstOrNull?.rec.id;
  }

  final String business;
  final String typeKey;
  final String? id;
  String title = '';
  Map<String, dynamic> values = {};
  String? fresh;
  int advance = 0;
  String? box;
  bool details = false;
  bool noTitle = false;
  Set<String> missing = {};

  SheetType get type => ledger.setup(business).type(typeKey)!;
  Iterable<FieldDef> get front => type.fields.where((f) => !f.more);
  Iterable<FieldDef> get back => type.fields.where((f) => f.more);

  void set(void Function() f) {
    f();
    noTitle = false;
    missing = {};
    notifyListeners();
  }

  void put(FieldDef f, Object? v) => set(() {
    values = {...values, f.key: v};
    // The usual price of what is chosen, until the person says another.
    if (f.type == FieldType.items && type.bills) {
      final sum = linesOf(v).fold(0, (a, l) => a + l.amount);
      if (sum > 0) values['amount'] = sum;
    }
  });

  Future<(String, Undo)?> save() async {
    final names = title.trim();
    missing = {
      for (final f in type.fields)
        if (f.required && values[f.key] == null && !(f.type == FieldType.contact && (fresh ?? '').trim().isNotEmpty)) f.key,
    };
    noTitle = names.isEmpty;
    if (noTitle || missing.isNotEmpty) {
      notifyListeners();
      return null;
    }
    final recs = ledger.clerk(business).sheet(
      type,
      business,
      names,
      values,
      before: ledger.notebook.find(id),
      newContact: fresh,
      advance: id == null ? advance : 0,
      box: box,
    );
    final undo = await ledger.save(recs);
    return (recs.firstWhere((r) => r.kind == Kind.sheet).id, undo);
  }
}

class SheetFormView extends StackedView<SheetFormViewModel> {
  const SheetFormView({required this.business, required this.type, this.id, super.key});

  final String business;
  final String type;
  final String? id;

  @override
  SheetFormViewModel viewModelBuilder(BuildContext context) => SheetFormViewModel(business, type, id);

  @override
  Widget builder(BuildContext context, SheetFormViewModel m, Widget? child) {
    final t = context.t;
    final type = m.type;
    Widget editor(FieldDef f) => FieldEditor(
      key: ValueKey(f.key),
      field: f,
      value: m.values[f.key],
      business: business,
      fresh: f.key == 'contact' ? m.fresh : null,
      onFresh: f.key == 'contact' ? (v) => m.set(() => m.fresh = v) : null,
      error: m.missing.contains(f.key) ? t.fillThis : null,
      onChanged: (v) => m.put(f, v),
    );
    return PageBack(
      title: id != null ? t.edit : (type.add == null ? context.own(type.label) : context.own(type.add)),
      sub: m.ledger.business(business)?.name,
      bottom: AButton(
        t.save,
        onTap: () async {
          final r = await m.save();
          if (r == null || !context.mounted) return;
          told(context, id == null ? t.written : t.changed, r.$2);
          if (id == null) {
            await nav.replaceWithSheetView(id: r.$1);
          } else {
            Navigator.pop(context);
          }
        },
      ),
      children: [
        AField(
          type.titleLabel == null ? t.name : context.own(type.titleLabel),
          error: m.noTitle ? t.needTitle : null,
          child: AInput(value: m.title, onChanged: (v) => m.title = v, autofocus: id == null),
        ),
        for (final f in m.front) editor(f),
        if (id == null && type.bills && (m.values['amount'] as int? ?? 0) > 0 && !m.ledger.isSeller(business))
          AField(
            t.advanceNow,
            hint: m.advance > 0 ? t.leftAmount(m.ledger.money((m.values['amount'] as int) - m.advance)) : null,
            child: AMoneyInput(
              value: m.advance,
              currency: m.ledger.currencyOf(m.ledger.spaceOf(business)),
              onChanged: (v) => m.set(() => m.advance = v),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 10),
          child: Wrap(
            spacing: 24,
            children: [
              if (m.back.isNotEmpty)
                ALink(
                  m.details ? t.lessDetails : t.moreDetails,
                  icon: m.details ? Icons.expand_less : Icons.expand_more,
                  onTap: () => m.set(() => m.details = !m.details),
                ),
              if (m.ledger.isMine(business))
                ALink(t.addField, icon: Icons.add, onTap: () => unawaited(editField(context, business: business, on: type.key))),
            ],
          ),
        ),
        if (m.details)
          for (final f in m.back) editor(f),
      ],
    );
  }
}
