import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/device.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/home/insight_text.dart';
import 'package:asakim/features/report/export.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

enum Span { day, week, month }

class ReportViewModel extends LedgerModel {
  ReportViewModel() : super(locator<LedgerService>());

  Span span = Span.month;
  late Period period = Period.month(ledger.today);

  Period _of(Day d) => switch (span) {
    Span.day => Period.day(d),
    Span.week => Period.week(d),
    Span.month => Period.month(d),
  };

  void pick(Span s) {
    span = s;
    period = _of(ledger.today);
    notifyListeners();
  }

  void go(int step) {
    period = step < 0 ? period.before : _of(addDays(period.to, 1));
    notifyListeners();
  }

  bool get current => period.has(ledger.today);
  Report get whole => ledger.books.report(period: period);
  Report get before => ledger.books.report(period: period.before);
  Report of(Business b) => ledger.books.report(business: b.rec.id, period: period);
  List<Business> get businesses => [...ledger.mine]..sort((a, b) => of(b).gain.compareTo(of(a).gain));
}

/// What the money did over a day, a week or a month, line by line.
class ReportView extends StackedView<ReportViewModel> {
  const ReportView({super.key});

  @override
  ReportViewModel viewModelBuilder(BuildContext context) => ReportViewModel();

  @override
  Widget builder(BuildContext context, ReportViewModel m, Widget? child) {
    final t = context.t;
    final l = m.ledger;
    final r = m.whole;
    final p = m.before;
    final cats = r.categories.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final best = r.items.entries.toList()..sort((a, b) => (b.value.$2 - b.value.$3).compareTo(a.value.$2 - a.value.$3));
    final insights = m.current ? l.advisor.insights() : const <Insight>[];
    final label = switch (m.span) {
      Span.day => context.day(m.period.from),
      Span.week => t.fromTo(context.date(m.period.from), context.date(m.period.to)),
      Span.month => '${context.month(m.period.from)} ${m.period.from.substring(0, 4)}',
    };
    return PageBack(
      title: t.report,
      children: [
        AFilterBar(
          children: [
            AChip(t.day, on: m.span == Span.day, onTap: () => m.pick(Span.day)),
            AChip(t.week, on: m.span == Span.week, onTap: () => m.pick(Span.week)),
            AChip(t.month, on: m.span == Span.month, onTap: () => m.pick(Span.month)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
          child: Row(
            children: [
              IconButton(tooltip: t.before, onPressed: () => m.go(-1), icon: const Icon(Icons.chevron_left, color: Tone.brand)),
              Expanded(child: Text(label, textAlign: TextAlign.center, style: Type.strong)),
              IconButton(
                tooltip: t.after,
                onPressed: m.current ? null : () => m.go(1),
                icon: Icon(Icons.chevron_right, color: m.current ? Tone.strong : Tone.brand),
              ),
            ],
          ),
        ),
        if (r.moves == 0)
          AEmpty(t.reportEmpty)
        else ...[
          ASums(
            lines: [
              (t.sold, l.money(r.sold)),
              if (r.cost != 0) (t.whatItCost, '−${l.money(r.cost)}'),
              if (r.spent != 0) (t.expenses, '−${l.money(r.spent)}'),
              if (r.lost > 0) (t.lost, '−${l.money(r.lost)}'),
              if (r.lost < 0) (t.found, l.money(-r.lost)),
            ],
            total: (r.gain < 0 ? t.youLose : t.youEarn, l.money(r.gain)),
            totalColor: r.gain < 0 ? Tone.bad : null,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 10, Gap.side, 0),
            child: Text(
              [
                if (r.drawn > 0) t.takenForMe(l.money(r.drawn)),
                if (p.moves > 0) r.gain >= p.gain ? t.betterThan(l.money(r.gain - p.gain)) : t.worseThan(l.money(p.gain - r.gain)),
              ].join(' '),
              style: Type.small,
            ),
          ),
          if (l.mine.length > 1)
            ASection(
              t.byBusiness,
              children: [
                for (final b in m.businesses)
                  ARow(
                    title: b.name,
                    sub: m.of(b).moves == 0 ? t.nothingYet : t.soldFor(l.money(m.of(b).sold)),
                    leading: ATile(iconOf(b.icon), size: 40),
                    value: l.money(m.of(b).gain),
                    valueColor: m.of(b).gain < 0 ? Tone.bad : null,
                    onTap: () => unawaited(nav.navigateToBusinessView(id: b.rec.id)),
                  ),
              ],
            ),
          if (best.isNotEmpty)
            ASection(
              t.whatBringsMost,
              children: [
                for (final e in best.take(5))
                  if (l.item(e.key) case final Item i)
                    ARow(
                      title: i.name,
                      sub: t.soldQty(formatQty(e.value.$1)),
                      strong: false,
                      value: l.money(e.value.$2 - e.value.$3),
                      valueColor: e.value.$2 < e.value.$3 ? Tone.bad : null,
                      onTap: () => unawaited(nav.navigateToItemView(id: i.rec.id)),
                    ),
              ],
            ),
          if (cats.isNotEmpty)
            ASection(
              t.whereItWent,
              children: [
                ASums(lines: [for (final e in cats) (context.own(l.catalog.categoryLabel(e.key)), l.money(e.value))]),
              ],
            ),
        ],
        if (insights.isNotEmpty)
          ASection(
            t.toKnow,
            children: [
              for (final i in insights.take(6)) Padding(padding: const EdgeInsets.only(bottom: 10), child: InsightCard(i)),
            ],
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.side, 24, Gap.side, 0),
          child: AButton(
            t.exportThis,
            outlined: true,
            icon: Icons.ios_share,
            onTap: r.moves == 0
                ? null
                : () => unawaited(
                    locator<Device>().shareFile('asakim-${m.period.from}-${m.period.to}.csv', exportCsv(context, m.period), 'text/csv'),
                  ),
          ),
        ),
      ],
    );
  }
}
