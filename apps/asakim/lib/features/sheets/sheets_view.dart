import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/sheets/sheet_row.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class SheetsViewModel extends LedgerModel {
  SheetsViewModel(this.business, this.typeKey) : super(locator<LedgerService>());

  final String business;
  final String typeKey;

  /// A stage, `past`, or null for all that is in progress.
  String? stage;

  SheetType? get type => ledger.setup(business).type(typeKey);
  List<Sheet> get open => ledger.sheets(business: business, type: type!.key, open: true);
  List<Sheet> get past => ledger.sheets(business: business, type: type!.key, open: false);
  List<Sheet> get list => stage == 'past' ? past : open.where((s) => stage == null || s.stage == stage).toList();

  void pick(String? s) {
    stage = stage == s ? null : s;
    notifyListeners();
  }
}

/// All the work of one section.
class SheetsView extends StackedView<SheetsViewModel> {
  const SheetsView({required this.business, required this.type, super.key});

  final String business;
  final String type;

  @override
  SheetsViewModel viewModelBuilder(BuildContext context) => SheetsViewModel(business, type);

  @override
  Widget builder(BuildContext context, SheetsViewModel m, Widget? child) {
    final t = context.t;
    final type = m.type;
    if (type == null) return PageBack(title: t.gone, children: [AEmpty(t.goneBody)]);
    final going = type.stages.where((s) => s.end == null).toList();
    final list = m.list;
    return PageBack(
      title: context.own(type.plural),
      sub: m.ledger.business(business)?.name,
      bottom: AButton(
        type.add == null ? t.add : context.own(type.add),
        icon: Icons.add,
        onTap: () => unawaited(nav.navigateToSheetFormView(business: business, type: type.key)),
      ),
      children: [
        if (type.stages.isNotEmpty && (m.open.isNotEmpty || m.past.isNotEmpty))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AFilterBar(
              children: [
                AChip('${t.inProgress} (${m.open.length})', on: m.stage == null, onTap: () => m.pick(null)),
                if (going.length > 1)
                  for (final s in going)
                    AChip(
                      '${context.own(s.label)} (${m.open.where((x) => x.stage == s.key).length})',
                      on: m.stage == s.key,
                      onTap: () => m.pick(s.key),
                    ),
                AChip('${t.finished} (${m.past.length})', on: m.stage == 'past', onTap: () => m.pick('past')),
              ],
            ),
          ),
        if (list.isEmpty) AEmpty(m.open.isEmpty && m.past.isEmpty ? (type.empty == null ? t.sectionEmpty : context.own(type.empty)) : t.nothingHere),
        for (final s in list.take(150)) SheetRow(s),
      ],
    );
  }
}

class AgendaViewModel extends LedgerModel {
  AgendaViewModel() : super(locator<LedgerService>());
}

/// Work of every business, by day.
class AgendaView extends StackedView<AgendaViewModel> {
  const AgendaView({super.key});

  @override
  AgendaViewModel viewModelBuilder(BuildContext context) => AgendaViewModel();

  @override
  Widget builder(BuildContext context, AgendaViewModel m, Widget? child) {
    final t = context.t;
    final all = m.ledger.agenda();
    final today = m.ledger.today;
    final late = all.where((s) => s.due!.compareTo(today) < 0).toList();
    final days = {for (final s in all) if (s.due!.compareTo(today) >= 0) s.due!};
    final many = m.ledger.all.length > 1;
    final free = m.ledger.sheets(open: true).where((s) => s.due == null && (m.ledger.typeOf(s)?.stages.isNotEmpty ?? false)).toList();
    return PageBack(
      title: t.todo,
      children: [
        if (all.isEmpty && free.isEmpty) AEmpty(t.agendaEmpty),
        if (late.isNotEmpty) ASection(t.late, top: 0, children: [for (final s in late) SheetRow(s, withBusiness: many)]),
        for (final d in days)
          ASection(context.day(d), top: late.isEmpty && d == days.first ? 0 : 20, children: [
            for (final s in all.where((s) => s.due == d)) SheetRow(s, withBusiness: many, withDay: false),
          ]),
        if (free.isNotEmpty) ASection(t.noDate, top: 20, children: [for (final s in free) SheetRow(s, withBusiness: many)]),
      ],
    );
  }
}
