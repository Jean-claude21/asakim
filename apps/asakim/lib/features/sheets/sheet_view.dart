import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/device.dart';
import 'package:asakim/core/fields/box_field.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/journal/move_row.dart';
import 'package:asakim/features/sheets/field_editor.dart';
import 'package:asakim/features/sheets/notes_part.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class SheetViewModel extends LedgerModel {
  SheetViewModel(this.id) : super(locator<LedgerService>());

  final String id;

  Sheet? get sheet {
    final r = ledger.notebook.find(id);
    return r == null || r.deleted ? null : Sheet(r);
  }

  SheetType? get type => sheet == null ? null : ledger.typeOf(sheet!);
  Books get books => ledger.notebook.books(sheet!.rec.space);
  bool get billed => books.billed(id);
  int get received => billed ? sheet!.amount - books.leftToPay(id) : books.advance(id);
  int get left => sheet!.amount - received;
  bool get seller => ledger.isSeller(sheet!.rec.business);
  List<Move> get moves => [
    for (final r in books.moves.reversed)
      if (Move(r).sheet == id) Move(r),
  ];

  /// Work linked to this one: a delivery of an order, a task.
  List<Sheet> get linked => [
    for (final s in ledger.sheets(business: sheet!.rec.business))
      if (s.rec.id != id && s.fields.values.contains(id)) s,
  ];

  Clerk get clerk => ledger.clerk(sheet!.rec.business);

  Future<Undo> go(StageDef to, {int paid = 0, String? box, Day? due}) =>
      ledger.save(clerk.stage(sheet!.rec, type!, to, paid: paid, box: box, due: due));

  Future<Undo> reopen() => ledger.save(clerk.reopen(sheet!.rec, type!, ledger.notebook.of(Kind.move, space: sheet!.rec.space)));

  Future<Undo> receive(int amount, String? box) => ledger.save([clerk.receive(sheet!.rec, amount, box)]);

  /// A sheet goes with its own sale, but money received stays in the journal.
  Future<Undo> delete() => ledger.notebook.delete([
    sheet!.rec,
    for (final x in moves)
      if (x.type == MoveType.sell) x.rec,
  ]);
}

/// One piece of work from start to end.
class SheetView extends StackedView<SheetViewModel> {
  const SheetView({required this.id, super.key});

  final String id;

  @override
  SheetViewModel viewModelBuilder(BuildContext context) => SheetViewModel(id);

  /// Moves forward. At the end of paid work, asks only what is received now.
  Future<void> _go(BuildContext context, SheetViewModel m, StageDef to) async {
    final t = context.t;
    if (to.end == 'done' && m.type!.bills && m.left > 0) {
      final r = await askMoney(context, title: t.leftToReceive(m.ledger.money(m.left, m.sheet!.rec.space)), amount: m.left, business: m.sheet!.rec.business, allowNone: true);
      if (r == null || !context.mounted) return;
      final undo = await m.go(to, paid: r.$1, box: r.$2);
      if (context.mounted) told(context, context.own(to.label), undo);
      return;
    }
    if (to.end == 'cancel') {
      final kept = m.received > 0 ? t.cancelKeeps(m.ledger.money(m.received, m.sheet!.rec.space)) : t.cancelBody;
      if (!await confirm(context, title: '${context.own(to.action)} ?', body: kept, yes: t.yes)) return;
    }
    final undo = await m.go(to);
    if (context.mounted) told(context, context.own(to.label), undo);
  }

  @override
  Widget builder(BuildContext context, SheetViewModel m, Widget? child) {
    final t = context.t;
    final s = m.sheet;
    final type = m.type;
    if (s == null || type == null) return PageBack(title: t.gone, children: [AEmpty(t.goneBody)]);
    final l = m.ledger;
    final sp = s.rec.space;
    final next = s.closed == null ? type.next(s.stage) : null;
    final way = type.stages.where((x) => x.end != 'cancel').toList();
    final at = way.indexWhere((x) => x.key == s.stage);
    final cancel = type.stages.where((x) => x.end == 'cancel').firstOrNull;
    final now = s.closed != null || type.stages.isEmpty ? null : type.stage(s.stage);
    final label = context.own(type.stage(s.stage)?.label);
    return PageBack(
      title: s.title,
      sub: '${context.own(type.label)} · ${l.business(s.rec.business)?.name ?? ''}',
      actions: [
        if (s.closed == null)
          IconButton(
            tooltip: t.edit,
            onPressed: () => unawaited(nav.navigateToSheetFormView(business: s.rec.business!, type: s.type, id: id)),
            icon: const Icon(Icons.edit_outlined, color: Tone.brand),
          ),
      ],
      bottom: next != null
          ? AButton(context.own(next.action), onTap: () => unawaited(_go(context, m, next)))
          : s.closed == 'done' && m.billed && m.left > 0
          ? AButton(t.receiveLeft(l.money(m.left, sp)), onTap: () => unawaited(_receive(context, m)))
          : null,
      children: [
        if (way.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (s.closed != 'cancel') ASteps(count: way.length, at: at, label: label),
                const SizedBox(height: 8),
                Text(label, style: Type.strong.copyWith(color: s.closed == 'cancel' ? Tone.bad : Tone.brand)),
              ],
            ),
          ),
        FieldValues(
          fields: type.fields.where((f) => f.key != 'amount' && f.key != 'cost').toList(),
          values: s.fields,
          space: sp,
        ),
        if (s.contact != null && l.contact(s.contact) != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.side),
            child: Wrap(
              spacing: 24,
              children: [
                ALink(t.seePerson, icon: Icons.person_outline, onTap: () => unawaited(nav.navigateToContactView(id: s.contact!))),
                if (l.contact(s.contact)!.phone.isNotEmpty)
                  ALink(
                    t.writeWhatsApp,
                    icon: Icons.chat_outlined,
                    onTap: () => unawaited(
                      locator<Device>().whatsApp(l.contact(s.contact)!.phone, t.sheetMessage(l.contact(s.contact)!.name, s.title, label.toLowerCase())),
                    ),
                  ),
              ],
            ),
          ),
        if (type.bills && s.amount > 0)
          ASection(
            t.money,
            action: s.closed == null && m.left > 0 && !m.seller ? ALink(t.receive, icon: Icons.add, onTap: () => unawaited(_receive(context, m))) : null,
            children: [
              ASums(
                lines: [
                  (t.price, l.money(s.amount, sp)),
                  (t.received, l.money(m.received, sp)),
                  if (!m.seller && s.cost > 0) (t.materialCost, l.money(s.cost, sp)),
                  if (!m.seller && m.books.spentOn(id) > 0) (t.boughtForIt, l.money(m.books.spentOn(id), sp)),
                ],
                total: s.closed == 'cancel' ? null : (t.leftToPay, l.money(m.left, sp)),
              ),
            ],
          ),
        NotesPart(on: s.rec),
        if (m.linked.isNotEmpty || (type.key == 'order' && (l.business(s.rec.business)?.has('deliveries') ?? false)))
          ASection(
            t.linked,
            children: [
              for (final x in m.linked)
                ARow(
                  title: x.title,
                  sub: context.own(l.typeOf(x)?.stage(x.stage)?.label),
                  leading: Icon(iconOf(l.typeOf(x)?.icon ?? 'list'), color: Tone.brand),
                  onTap: () => unawaited(nav.navigateToSheetView(id: x.rec.id)),
                ),
              if (type.key == 'order' && s.closed != 'cancel' && !m.linked.any((x) => x.type == 'delivery'))
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.side),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ALink(
                      t.planDelivery,
                      icon: Icons.local_shipping_outlined,
                      onTap: () async {
                        final d = l.setup(s.rec.business!).type('delivery')!;
                        final recs = m.clerk.sheet(d, s.rec.business!, s.title, {'contact': s.contact, 'due': s.due, 'order': id});
                        await l.save(recs);
                        await nav.navigateToSheetFormView(business: s.rec.business!, type: 'delivery', id: recs.last.id);
                      },
                    ),
                  ),
                ),
            ],
          ),
        if (m.moves.isNotEmpty) ASection(t.history, children: [for (final x in m.moves) MoveRow(x)]),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.side, 20, Gap.side, 0),
          child: Wrap(
            spacing: 24,
            children: [
              if (now != null && cancel != null) ALink(context.own(cancel.action), danger: true, onTap: () => unawaited(_go(context, m, cancel))),
              if (s.closed != null)
                ALink(
                  t.reopen,
                  icon: Icons.undo,
                  onTap: () async {
                    final u = await m.reopen();
                    if (context.mounted) told(context, t.reopened, u);
                  },
                ),
              if (!m.seller)
                ALink(
                  t.delete,
                  danger: true,
                  icon: Icons.delete_outline,
                  onTap: () async {
                    final u = await m.delete();
                    if (!context.mounted) return;
                    told(context, t.deleted, u);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _receive(BuildContext context, SheetViewModel m) async {
    final r = await askMoney(context, title: context.t.receive, amount: m.left, business: m.sheet!.rec.business);
    if (r == null || !context.mounted) return;
    final undo = await m.receive(r.$1, r.$2);
    if (context.mounted) told(context, context.t.collectedDone(m.ledger.money(r.$1, m.sheet!.rec.space)), undo);
  }
}

/// An amount and where it goes.
Future<(int, String?)?> askMoney(BuildContext context, {required String title, required int amount, String? business, bool allowNone = false}) {
  final l = ledgerNow;
  var v = amount;
  var box = l.boxes(business).firstOrNull?.rec.id;
  return openPanel<(int, String?)>(
    context,
    title: title,
    children: (context) => [
      StatefulBuilder(
        builder: (context, set) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AField(
              context.t.howMuch,
              hint: v < amount ? context.t.leftAmount(l.money(amount - v, l.spaceOf(business))) : null,
              child: AMoneyInput(value: v, currency: l.currencyOf(l.spaceOf(business)), onChanged: (x) => set(() => v = x > amount ? amount : x)),
            ),
            if (v > 0) AField(context.t.whereGoes, child: BoxField(value: box, business: business, onChanged: (x) => set(() => box = x))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.side),
              child: AButton(
                v > 0 ? context.t.receivedAmount(l.money(v, l.spaceOf(business))) : context.t.nothingReceived,
                onTap: v > 0 || allowNone ? () => Navigator.pop(context, (v, box)) : null,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
