import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/journal/move_row.dart';
import 'package:asakim/features/log/gestures.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class MoveViewModel extends LedgerModel {
  MoveViewModel(this.id) : super(locator<LedgerService>());

  final String id;

  Move? get move {
    final r = ledger.notebook.find(id);
    return r == null || r.deleted ? null : Move(r);
  }

  Fact? get fact => move == null ? null : ledger.notebook.books(move!.rec.space).facts[id];

  /// A seller corrects only what they wrote.
  bool get canChange => !ledger.isSeller(move!.rec.business) || move!.rec.author == ledger.personName;

  /// The other parts of a shared expense go with it.
  Future<Undo> delete() {
    final g = move!.group;
    return ledger.notebook.delete([
      for (final r in ledger.notebook.of(Kind.move, space: move!.rec.space))
        if (r.id == id || (g != null && r.data['group'] == g)) r,
    ]);
  }
}

/// One gesture: what it was, what it changed, how to correct it.
class MoveView extends StackedView<MoveViewModel> {
  const MoveView({required this.id, super.key});

  final String id;

  @override
  MoveViewModel viewModelBuilder(BuildContext context) => MoveViewModel(id);

  @override
  Widget builder(BuildContext context, MoveViewModel m, Widget? child) {
    final t = context.t;
    final x = m.move;
    if (x == null) return PageBack(title: t.gone, children: [AEmpty(t.goneBody)]);
    final l = m.ledger;
    final f = m.fact;
    final sp = x.rec.space;
    final photo = pictureOf(x.rec.data['photo']);
    final sheet = l.notebook.find(x.sheet);
    final bySheet = sheet != null && x.type == MoveType.sell;
    return PageBack(
      title: moveTitle(context, x),
      sub: '${gestureTitle(t, x.type!)} · ${context.day(x.day)}',
      bottom: m.canChange && !bySheet
          ? AButton(t.correct, outlined: true, onTap: () => unawaited(nav.navigateToMoveFormView(drafts: [Draft.of(x)])))
          : null,
      children: [
        ASums(
          lines: [
            if (l.business(x.rec.business) case final Business b) (t.business, b.name),
            if (l.contact(x.contact) case final Contact c) (t.person, c.name),
            for (final i in x.lines)
              if (l.item(i.item) case final Item it) (it.name, '${formatQty(i.qty)}${i.amount > 0 ? ' · ${l.money(i.amount, sp)}' : ''}'),
            if (x.category != null) (t.kind, context.own(l.catalog.categoryLabel(x.category!))),
            if (x.amount > 0) (t.amount, l.money(x.amount, sp)),
            if (x.type == MoveType.countBox) (t.countedMoney, l.money(x.counted, sp)),
            if (x.type == MoveType.countItem) (t.countedItems, formatQty(x.countedQty)),
            if (x.paid < x.amount && x.type != MoveType.openDebt) (t.paidNow, l.money(x.paid, sp)),
            if (l.box(x.box) case final CashBox b when x.paid > 0 || x.type == MoveType.countBox) (t.box, b.name),
            if (x.due != null) (t.dueWhen, context.day(x.due!)),
            if (x.label.isNotEmpty && x.lines.isNotEmpty) (t.noteLabel, x.label),
            if ((x.rec.author ?? '').isNotEmpty) (t.writtenBy, x.rec.author!),
          ],
        ),
        if (f != null && x.type == MoveType.sell && !l.isSeller(x.rec.business)) ...[
          const SizedBox(height: 16),
          ASums(
            lines: [(t.sold, l.money(f.sold, sp)), if (f.cost != 0) (t.itCost, '−${l.money(f.cost, sp)}')],
            total: (t.earned, l.money(f.gain, sp)),
            totalColor: f.gain < 0 ? Tone.bad : null,
          ),
          if (f.cost == 0 && l.item(x.lines.firstOrNull?.item)?.nature == 'product')
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: ANotice(
                title: t.iNoCost(l.item(x.lines.first.item)!.name),
                body: t.iNoCostBody,
                actions: [ALink(t.seeItem, onTap: () => unawaited(nav.navigateToItemView(id: x.lines.first.item)))],
              ),
            ),
        ],
        if (f != null && f.lost != 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 16, Gap.side, 0),
            child: Text(f.lost > 0 ? t.missingWas(l.money(f.lost, sp)) : t.extraWas(l.money(-f.lost, sp)), style: Type.body),
          ),
        if (photo != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 20, Gap.side, 0),
            child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image(image: photo, semanticLabel: t.photo)),
          ),
        if (sheet != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: ARow(
              title: Sheet(sheet).title,
              sub: bySheet ? t.changeOnSheet : null,
              leading: const Icon(Icons.assignment_outlined, color: Tone.brand),
              trailing: const Icon(Icons.chevron_right, color: Tone.soft),
              onTap: () => unawaited(nav.navigateToSheetView(id: sheet.id)),
            ),
          ),
        if (m.canChange && !bySheet)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 18, Gap.side, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ALink(
                t.delete,
                danger: true,
                icon: Icons.delete_outline,
                onTap: () async {
                  final undo = await m.delete();
                  if (!context.mounted) return;
                  told(context, t.deleted, undo);
                  Navigator.pop(context);
                },
              ),
            ),
          ),
      ],
    );
  }
}
