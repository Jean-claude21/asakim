import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/items/item_panel.dart';
import 'package:asakim/features/items/recipe_panel.dart';
import 'package:asakim/features/journal/move_row.dart';
import 'package:asakim/features/sheets/field_editor.dart';
import 'package:asakim/features/sheets/notes_part.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class ItemViewModel extends LedgerModel {
  ItemViewModel(this.id) : super(locator<LedgerService>());

  final String id;

  Item? get item {
    final i = ledger.item(id);
    return i == null || i.rec.deleted ? null : i;
  }

  Business get business => ledger.business(item!.rec.business)!;
  Books get books => ledger.booksOf(item!.rec.business);
  num get stock => books.stock(id);
  num get out => books.heldOut(id, ledger.setup(business.rec.id).holds);
  bool get seller => ledger.isSeller(item!.rec.business);
  bool get pinned => business.shortcuts.any((s) => s['item'] == id);
  PriceAdvice get advice => ledger.advisor.price(item!, ledger.currencyOf(item!.rec.space));
  List<Move> get moves => [
    for (final r in books.moves.reversed)
      if (Move(r).lines.any((l) => l.item == id)) Move(r),
  ];

  Future<void> pin(bool on) => ledger.save([
    business.rec.put({
      'shortcuts': [
        ...business.shortcuts.where((s) => s['item'] != id),
        if (on) {'item': id},
      ],
    }),
  ]);
}

/// One item: what is left, the price it needs, what happened to it.
class ItemView extends StackedView<ItemViewModel> {
  const ItemView({required this.id, super.key});

  final String id;

  @override
  ItemViewModel viewModelBuilder(BuildContext context) => ItemViewModel(id);

  @override
  Widget builder(BuildContext context, ItemViewModel m, Widget? child) {
    final t = context.t;
    final i = m.item;
    if (i == null) return PageBack(title: t.gone, children: [AEmpty(t.goneBody)]);
    final l = m.ledger;
    final sp = i.rec.space;
    final b = m.business;
    final unit = i.unit.isEmpty ? '' : ' ${i.unit}';
    final advice = m.advice;
    final keeps = i.tracked;
    final extra = l.setup(b.rec.id).extra('item');
    final photo = pictureOf(i.rec.data['photo']);
    void log(MoveType g) => unawaited(
      nav.navigateToMoveFormView(
        drafts: [
          Draft(
            type: g,
            business: b.rec.id,
            lines: [Line(item: id, amount: g == MoveType.sell ? i.price : 0)],
            amount: g == MoveType.sell ? i.price : 0,
            counted: g == MoveType.countItem ? m.stock : 0,
          ),
        ],
      ),
    );
    return PageBack(
      title: i.name,
      sub: b.name,
      actions: [
        if (!m.seller)
          IconButton(
            tooltip: t.edit,
            onPressed: () => unawaited(editItem(context, business: b.rec.id, item: i)),
            icon: const Icon(Icons.edit_outlined, color: Tone.brand),
          ),
      ],
      bottom: i.nature == 'material' ? null : AButton(t.gSell, onTap: () => log(MoveType.sell)),
      children: [
        if (photo != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AspectRatio(aspectRatio: 4 / 3, child: Image(image: photo, fit: BoxFit.cover, semanticLabel: i.name)),
            ),
          ),
        ASums(
          lines: [
            if (i.price > 0) (t.sellPrice, l.money(i.price, sp)),
            if (!m.seller && advice.cost > 0) (i.nature == 'service' ? t.costService : t.costUnit, l.money(advice.cost, sp)),
            if (keeps) (t.leftNow, '${formatQty(m.stock)}$unit'),
            if (m.out > 0) (t.outNow, '${formatQty(m.out)}$unit'),
          ],
        ),
        if (extra.isNotEmpty)
          FieldValues(fields: extra, values: (i.rec.data['fields'] as Map?)?.cast<String, dynamic>() ?? const {}, space: sp),
        if (!m.seller) ...[
          if (keeps)
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.side, 8, Gap.side, 0),
              child: Wrap(
                spacing: 24,
                children: [
                  if (b.has('making') && i.nature == 'product') ALink(t.gMake, onTap: () => log(MoveType.make)),
                  ALink(t.gBuy, onTap: () => log(MoveType.buy)),
                  ALink(t.gCountItem, onTap: () => log(MoveType.countItem)),
                ],
              ),
            ),
          if (i.nature != 'material' && advice.floor > 0)
            ASection(
              t.priceNeeded,
              children: [
                ASums(
                  lines: [
                    (t.eachCosts, l.money(advice.cost, sp)),
                    if (advice.share > 0) (t.eachCarries, l.money(advice.share, sp)),
                  ],
                  total: (t.neverUnder, l.money(advice.floor, sp)),
                  totalColor: i.price > 0 && i.price < advice.floor ? Tone.bad : null,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.side, 8, Gap.side, 0),
                  child: Text(
                    i.price > 0 && i.price < advice.floor
                        ? t.sellingUnder(l.money(advice.floor - i.price, sp))
                        : t.advisedPrice(l.money(advice.advised, sp)),
                    style: Type.body,
                  ),
                ),
              ],
            ),
          if (b.has('making') && i.nature == 'product')
            ASection(
              t.recipe,
              action: ALink(i.recipe.isEmpty ? t.add : t.edit, onTap: () => unawaited(editRecipe(context, i))),
              children: [
                if (i.recipe.isEmpty) AEmpty(t.recipeEmpty),
                if (i.recipe.isNotEmpty)
                  ASums(
                    lines: [
                      for (final r in i.recipe)
                        if (l.item(r.item) case final Item x) (x.name, '${formatQty(r.qty)}${x.unit.isEmpty ? '' : ' ${x.unit}'}'),
                    ],
                    total: (t.givesQty, formatQty(i.batch)),
                  ),
              ],
            ),
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: ASwitch(title: t.pin, sub: t.pinHint, icon: Icons.push_pin_outlined, on: m.pinned, onChanged: (v) => unawaited(m.pin(v))),
          ),
        ],
        NotesPart(on: i.rec),
        if (m.moves.isNotEmpty) ASection(t.history, children: [for (final x in m.moves.take(20)) MoveRow(x)]),
        if (!m.seller)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 20, Gap.side, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ALink(
                t.delete,
                danger: true,
                icon: Icons.delete_outline,
                onTap: () async {
                  final u = await l.notebook.delete([i.rec]);
                  if (!context.mounted) return;
                  told(context, t.itemDeleted, u);
                  Navigator.pop(context);
                },
              ),
            ),
          ),
      ],
    );
  }
}
