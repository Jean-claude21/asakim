import 'package:asakim/core/fields/items_field.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// What goes into a batch, and how many pieces it gives.
Future<void> editRecipe(BuildContext context, Item item) async {
  final l = ledgerNow;
  final business = item.rec.business!;
  var lines = item.recipe;
  var batch = item.batch;
  var fresh = '';
  var cost = 0;
  await openPanel<void>(
    context,
    title: context.t.recipeOf(item.name),
    children: (context) => [
      StatefulBuilder(
        builder: (context, set) {
          final t = context.t;
          final materials = l.items(business).where((i) => i.rec.id != item.rec.id && i.nature != 'service').toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (materials.isNotEmpty)
                AField(
                  t.recipeUses,
                  child: ItemsField(items: materials, lines: lines, price: (_) => 0, onChanged: (v) => set(() => lines = v)),
                ),
              AField(t.newMaterial, child: AInput(value: fresh, hint: t.newMaterialHint, onChanged: (v) => set(() => fresh = v))),
              if (fresh.trim().isNotEmpty) ...[
                AField(
                  t.materialUnitCost,
                  child: AMoneyInput(value: cost, currency: l.currencyOf(l.spaceOf(business)), onChanged: (v) => cost = v),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 20),
                  child: AButton(
                    t.addMaterial,
                    outlined: true,
                    onTap: () async {
                      final r = l.clerk(business).item(business, fresh, cost: cost, nature: 'material');
                      await l.save([r]);
                      set(() {
                        lines = [...lines, Line(item: r.id)];
                        fresh = '';
                        cost = 0;
                      });
                    },
                  ),
                ),
              ],
              AField(
                t.givesQty,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AStepper(value: batch, min: 1, less: t.less, more: t.more, onChanged: (v) => set(() => batch = v)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.side),
                child: AButton(
                  t.save,
                  onTap: () async {
                    final kept = [
                      for (final x in lines)
                        if (x.qty > 0) {'item': x.item, 'qty': x.qty},
                    ];
                    await l.save([item.rec.put({'recipe': kept.isEmpty ? null : kept, 'batch': batch < 1 ? 1 : batch})]);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ),
            ],
          );
        },
      ),
    ],
  );
}
