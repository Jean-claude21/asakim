import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class BoxesViewModel extends LedgerModel {
  BoxesViewModel() : super(locator<LedgerService>());
}

/// Where the money is kept.
class BoxesView extends StackedView<BoxesViewModel> {
  const BoxesView({super.key});

  @override
  BoxesViewModel viewModelBuilder(BuildContext context) => BoxesViewModel();

  Future<void> _edit(BuildContext context, LedgerService l, [CashBox? box]) async {
    var name = box?.name ?? '';
    var opening = box?.opening ?? 0;
    var icon = box?.icon ?? 'bank';
    var missing = false;
    final used = box != null && l.books.moves.any((r) => Move(r).box == box.rec.id || Move(r).toBox == box.rec.id);
    await openPanel<void>(
      context,
      title: box == null ? context.t.newBox : context.t.edit,
      children: (context) => [
        StatefulBuilder(
          builder: (context, set) {
            final t = context.t;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AField(t.name, error: missing ? t.nameMissing : null, child: AInput(value: name, hint: t.boxHint, onChanged: (v) => name = v)),
                AField(
                  t.kind,
                  child: AChips(
                    children: [
                      for (final b in l.catalog.boxes)
                        AChip(context.own(b['label']), icon: iconOf(b['icon'] as String), on: icon == b['icon'], onTap: () => set(() => icon = b['icon'] as String)),
                      AChip(t.savings, icon: iconOf('savings'), on: icon == 'savings', onTap: () => set(() => icon = 'savings')),
                    ],
                  ),
                ),
                AField(
                  t.openingMoney,
                  hint: t.openingHint,
                  child: AMoneyInput(value: opening, currency: l.currency, onChanged: (v) => opening = v),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.side),
                  child: AButton(
                    t.save,
                    onTap: () async {
                      if (name.trim().isEmpty) return set(() => missing = true);
                      final r = box?.rec ?? l.clerk().box(name, icon, 0).put({'order': l.boxes().length});
                      await l.save([r.put({'name': name.trim(), 'icon': icon, 'opening': opening})]);
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ),
                if (box != null && l.boxes().length > 1)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Gap.side, 8, Gap.side, 0),
                    child: used
                        ? Text(t.boxUsed, style: Type.small)
                        : ALink(
                            t.delete,
                            danger: true,
                            icon: Icons.delete_outline,
                            onTap: () async {
                              final u = await l.notebook.delete([box.rec]);
                              if (!context.mounted) return;
                              told(context, t.deleted, u);
                              Navigator.pop(context);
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

  @override
  Widget builder(BuildContext context, BoxesViewModel m, Widget? child) {
    final t = context.t;
    final l = m.ledger;
    void log(Draft d) => unawaited(nav.navigateToMoveFormView(drafts: [d]));
    return PageBack(
      title: t.moneyYouHave,
      sub: t.inAll(l.money(l.books.cash)),
      children: [
        for (final b in l.boxes())
          ARow(
            title: b.name,
            leading: ATile(iconOf(b.icon), size: 44),
            value: l.money(l.books.box(b.rec.id)),
            valueColor: l.books.box(b.rec.id) < 0 ? Tone.bad : null,
            onTap: () => unawaited(_edit(context, l, b)),
          ),
        const SizedBox(height: 14),
        ARow(title: t.gTransfer, sub: t.gTransferHint, leading: const Icon(Icons.swap_horiz, color: Tone.brand), onTap: () => log(Draft(type: MoveType.transfer))),
        ARow(title: t.gCountBox, sub: t.gCountBoxHint, leading: const Icon(Icons.calculate_outlined, color: Tone.brand), onTap: () => log(Draft(type: MoveType.countBox))),
        ARow(title: t.gPut, sub: t.gPutHint, leading: const Icon(Icons.add_card_outlined, color: Tone.brand), onTap: () => log(Draft(type: MoveType.put))),
        ARow(title: t.gDraw, sub: t.gDrawHint, leading: const Icon(Icons.home_outlined, color: Tone.brand), onTap: () => log(Draft(type: MoveType.draw))),
        ARow(title: t.newBox, leading: const Icon(Icons.add, color: Tone.brand), onTap: () => unawaited(_edit(context, l))),
      ],
    );
  }
}
