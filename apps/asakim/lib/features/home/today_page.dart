import 'dart:async';

import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/home/insight_text.dart';
import 'package:asakim/features/home/today_viewmodel.dart';
import 'package:asakim/features/log/sentence_bar.dart';
import 'package:asakim/features/me/sync_dot.dart';
import 'package:asakim/features/sheets/sheet_row.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

/// What to do today, what each business brings in, the money there is, who owes.
class TodayPage extends StackedView<TodayViewModel> {
  const TodayPage({required this.openDebts, super.key});

  final VoidCallback openDebts;

  @override
  TodayViewModel viewModelBuilder(BuildContext context) => TodayViewModel();

  @override
  Widget builder(BuildContext context, TodayViewModel m, Widget? child) {
    final t = context.t;
    final l = m.ledger;
    final name = l.personName;
    final insight = m.insight;
    final offer = m.offer;
    final due = m.due;
    return APage(
      title: name.isEmpty ? t.hello : t.helloName(name),
      sub: context.day(l.today) == t.today ? toBeginning(MaterialLocalizations.of(context).formatFullDate(l.now())) : null,
      actions: const [SyncDot()],
      children: [
        const SentenceBar(),
        if (m.quick.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: AFilterBar(
              children: [
                for (final i in m.quick)
                  AChip(
                    '${i.name} · ${l.money(i.price, l.spaceOf(i.rec.business))}',
                    icon: Icons.sell_outlined,
                    on: false,
                    onTap: () => unawaited(nav.navigateToMoveFormView(drafts: [m.sale(i)])),
                  ),
              ],
            ),
          ),
        if (offer != null)
          Padding(padding: const EdgeInsets.only(top: 20), child: _Offer(m, offer))
        else if (insight != null)
          Padding(padding: const EdgeInsets.only(top: 20), child: InsightCard(insight)),
        if (due.isNotEmpty || m.upcoming != null)
          ASection(
            due.isNotEmpty ? t.todo : t.nextWork,
            top: 24,
            action: ALink(t.seeAll, onTap: () => unawaited(nav.navigateToAgendaView())),
            children: [
              for (final s in due.isNotEmpty ? due.take(4) : [m.upcoming!]) SheetRow(s, withBusiness: l.all.length > 1),
              if (due.length > 4)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.side),
                  child: Text(t.andMore(due.length - 4), style: Type.small),
                ),
            ],
          ),
        if (m.mine.isNotEmpty) ...[
          ASection(
            t.earnedIn(context.month(l.today)),
            top: 24,
            action: ALink(t.report, onTap: () => unawaited(nav.navigateToReportView())),
            children: [
              if (m.mine.length > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 6),
                  child: Text(
                    l.money(m.whole.gain),
                    style: Type.title.copyWith(color: m.whole.gain < 0 ? Tone.bad : null, fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                ),
              for (final b in m.mine) _BusinessRow(m, b),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.side),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ALink(t.addBusiness, icon: Icons.add, onTap: () => unawaited(nav.navigateToFirstDayView(first: false))),
                ),
              ),
            ],
          ),
        ],
        if (m.shared.isNotEmpty)
          ASection(
            t.sharedWithYou,
            top: 24,
            children: [
              for (final b in m.shared)
                ARow(
                  title: b.name,
                  sub: t.ownedBy(l.notebook.sharedSpace(b.rec.space)?.owner ?? ''),
                  leading: ATile(iconOf(b.icon)),
                  trailing: const Icon(Icons.chevron_right, color: Tone.soft),
                  onTap: () => unawaited(nav.navigateToBusinessView(id: b.rec.id)),
                ),
            ],
          ),
        if (m.mine.isNotEmpty)
          ASection(
            t.moneyYouHave,
            top: 24,
            action: ALink(t.manage, onTap: () => unawaited(nav.navigateToBoxesView())),
            children: [
              for (final b in l.boxes())
                ARow(
                  title: b.name,
                  strong: false,
                  leading: Icon(iconOf(b.icon), color: Tone.soft),
                  value: l.money(l.books.box(b.rec.id)),
                  valueColor: l.books.box(b.rec.id) < 0 ? Tone.bad : null,
                ),
              if (m.owed > 0)
                ARow(title: t.owedToYou, strong: false, leading: const Icon(Icons.call_received, color: Tone.soft), value: l.money(m.owed), onTap: openDebts),
              if (m.owe > 0)
                ARow(title: t.youOweOthers, strong: false, leading: const Icon(Icons.call_made, color: Tone.soft), value: l.money(m.owe), onTap: openDebts),
            ],
          ),
      ],
    );
  }
}

String toBeginning(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

class _BusinessRow extends StatelessWidget {
  const _BusinessRow(this.m, this.b);

  final TodayViewModel m;
  final Business b;

  @override
  Widget build(BuildContext context) {
    final r = m.of(b);
    final t = context.t;
    return ARow(
      title: b.name,
      sub: r.moves == 0 ? t.nothingYet : (r.gain < 0 ? t.losesMoney : t.soldFor(m.ledger.money(r.sold))),
      leading: ATile(iconOf(b.icon)),
      value: m.ledger.money(r.gain),
      valueColor: r.gain < 0 ? Tone.bad : null,
      onTap: () => unawaited(nav.navigateToBusinessView(id: b.rec.id)),
    );
  }
}

class _Offer extends StatelessWidget {
  const _Offer(this.m, this.o);

  final TodayViewModel m;
  final ({String business, String module}) o;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final mod = m.ledger.catalog.module(o.module)!;
    return ANotice(
      title: t.offerTitle(context.own(mod.label), m.ledger.business(o.business)!.name),
      body: context.own(mod.hint),
      actions: [
        ALink(t.yesAdd, onTap: () => unawaited(m.accept(o.business, o.module))),
        ALink(t.notNow, onTap: () => unawaited(m.refuse(o.business, o.module))),
      ],
    );
  }
}
