import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/items/item_panel.dart';
import 'package:asakim/features/journal/move_row.dart';
import 'package:asakim/features/sheets/sheet_row.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class BusinessViewModel extends LedgerModel {
  BusinessViewModel(this.id) : super(locator<LedgerService>());

  final String id;

  Business? get b {
    final x = ledger.business(id);
    return x == null || x.rec.deleted ? null : x;
  }

  bool get seller => ledger.isSeller(id);
  bool get mine => ledger.isMine(id);
  Setup get setup => ledger.setup(id);
  Books get books => ledger.booksOf(id);
  Report get report => books.report(business: id, period: Period.month(ledger.today));
  List<Item> get items => ledger.items(id);
  List<Move> get moves => [
    for (final r in books.moves.reversed)
      if (r.business == id) Move(r),
  ];
  int get owed => books.owedToMe.where((d) => d.businesses.contains(id)).fold(0, (a, d) => a + d.amount);
  num free(Item i) => books.stock(i.rec.id) - books.heldOut(i.rec.id, setup.holds);
  num out(Item i) => books.heldOut(i.rec.id, setup.holds);
}

/// One business: what it earns and why, then its own sections.
class BusinessView extends StackedView<BusinessViewModel> {
  const BusinessView({required this.id, super.key});

  final String id;

  @override
  BusinessViewModel viewModelBuilder(BuildContext context) => BusinessViewModel(id);

  @override
  Widget builder(BuildContext context, BusinessViewModel m, Widget? child) {
    final t = context.t;
    final b = m.b;
    if (b == null) return PageBack(title: t.gone, children: [AEmpty(t.goneBody)]);
    final l = m.ledger;
    final r = m.report;
    final items = m.items;
    final sp = b.rec.space;
    final moves = m.moves;
    return PageBack(
      title: b.name,
      sub: m.mine ? (context.own(l.catalog.trade(b.trade).label) == b.name ? null : context.own(l.catalog.trade(b.trade).label)) : t.ownedBy(l.notebook.sharedSpace(sp)?.owner ?? ''),
      actions: [
        if (m.mine)
          IconButton(
            tooltip: t.adapt,
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            onPressed: () => unawaited(nav.navigateToAdaptView(id: id)),
            icon: const Icon(Icons.tune, color: Tone.brand),
          ),
      ],
      bottom: AButton(t.logFor(b.name), icon: Icons.add, onTap: () => unawaited(nav.navigateToLogView(business: id))),
      children: [
        if (!m.seller)
          ASection(
            toStart(context.month(l.today)),
            top: 0,
            children: [
              if (r.moves == 0)
                AEmpty(t.businessEmpty)
              else
                ASums(
                  lines: [
                    (t.sold, l.money(r.sold, sp)),
                    if (r.cost != 0) (t.whatItCost, '−${l.money(r.cost, sp)}'),
                    if (r.spent != 0) (t.expenses, '−${l.money(r.spent, sp)}'),
                    if (r.lost > 0) (t.lost, '−${l.money(r.lost, sp)}'),
                    if (r.lost < 0) (t.found, l.money(-r.lost, sp)),
                  ],
                  total: (r.gain < 0 ? t.youLose : t.youEarn, l.money(r.gain, sp)),
                  totalColor: r.gain < 0 ? Tone.bad : null,
                ),
              if (r.drawn > 0 || m.owed > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.side, 8, Gap.side, 0),
                  child: Text(
                    [if (r.drawn > 0) t.takenForMe(l.money(r.drawn, sp)), if (m.owed > 0) t.stillOwed(l.money(m.owed, sp))].join(' '),
                    style: Type.small,
                  ),
                ),
            ],
          ),
        for (final type in m.setup.sheets) _SheetPart(m, type),
        ASection(
          items.isNotEmpty && items.every((i) => i.nature == 'service') ? t.services : t.items,
          action: m.seller ? null : ALink(t.add, icon: Icons.add, onTap: () => unawaited(editItem(context, business: id))),
          children: [
            if (items.isEmpty) AEmpty(t.itemsEmpty),
            for (final i in items.take(8)) ItemRow(m, i),
            if (items.length > 8)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.side),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ALink(t.seeAllCount(items.length), onTap: () => unawaited(nav.navigateToItemsView(business: id))),
                ),
              ),
          ],
        ),
        if (b.has('members') && m.mine)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: ARow(
              title: t.team,
              sub: t.teamHint,
              leading: const Icon(Icons.group_add_outlined, color: Tone.brand),
              trailing: const Icon(Icons.chevron_right, color: Tone.soft),
              onTap: () => unawaited(nav.navigateToTeamView()),
            ),
          ),
        if (moves.isNotEmpty)
          ASection(
            t.lastWritten,
            action: ALink(t.seeAll, onTap: () => unawaited(nav.navigateToHistoryView(business: id))),
            children: [for (final x in moves.take(4)) MoveRow(x)],
          ),
      ],
    );
  }
}

String toStart(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

class _SheetPart extends StatelessWidget {
  const _SheetPart(this.m, this.type);

  final BusinessViewModel m;
  final SheetType type;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final all = m.ledger.sheets(business: m.id, type: type.key, open: true);
    void open() => unawaited(nav.navigateToSheetsView(business: m.id, type: type.key));
    return ASection(
      context.own(type.plural),
      action: all.isEmpty
          ? ALink(t.add, icon: Icons.add, onTap: () => unawaited(nav.navigateToSheetFormView(business: m.id, type: type.key)))
          : ALink(t.seeAll, onTap: open),
      children: [
        if (all.isEmpty) AEmpty(type.empty == null ? t.sectionEmpty : context.own(type.empty)),
        for (final s in all.take(3)) SheetRow(s),
        if (all.length > 3)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.side),
            child: Text(t.andMore(all.length - 3), style: Type.small),
          ),
      ],
    );
  }
}

class ItemRow extends StatelessWidget {
  const ItemRow(this.m, this.i, {super.key});

  final BusinessViewModel m;
  final Item i;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final l = m.ledger;
    final keeps = i.tracked && ((m.b?.has('stock') ?? false) || (m.b?.has('making') ?? false) || (m.b?.has('rentals') ?? false));
    final low = keeps && !m.seller && l.advisor.isLow(i);
    final out = keeps ? m.out(i) : 0;
    final unit = i.unit.isEmpty ? '' : ' ${i.unit}';
    return ARow(
      title: i.name,
      sub: [
        if (i.nature == 'material') t.material,
        if (keeps && (out > 0 || m.books.counted(i.rec.id))) out > 0 ? (m.books.counted(i.rec.id) ? t.freeOut(formatQty(m.free(i)), formatQty(out)) : t.outOnly(formatQty(out))) : t.leftQty('${formatQty(m.books.stock(i.rec.id))}$unit'),
        if (low) t.almostOut,
      ].join(' · '),
      leading: ATile(iconOf(i.nature == 'service' ? 'star' : i.nature == 'material' ? 'basket' : 'box'), size: 44, image: pictureOf(i.rec.data['photo'])),
      value: i.price > 0 ? l.money(i.price, i.rec.space) : null,
      onTap: () => unawaited(nav.navigateToItemView(id: i.rec.id)),
    );
  }
}

class ItemsView extends StackedView<BusinessViewModel> {
  const ItemsView({required this.business, super.key});

  final String business;

  @override
  BusinessViewModel viewModelBuilder(BuildContext context) => BusinessViewModel(business);

  @override
  Widget builder(BuildContext context, BusinessViewModel m, Widget? child) {
    final t = context.t;
    return PageBack(
      title: t.items,
      sub: m.b?.name,
      bottom: m.seller ? null : AButton(t.newItem, icon: Icons.add, onTap: () => unawaited(editItem(context, business: business))),
      children: [
        if (m.items.isEmpty) AEmpty(t.itemsEmpty),
        for (final i in m.items) ItemRow(m, i),
      ],
    );
  }
}
