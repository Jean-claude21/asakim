import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// The answer to a question, with the period it covers. The number comes from the books.
class AnswerCard extends StatelessWidget {
  const AnswerCard(this.answer, {super.key});

  final Answer answer;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final l = ledgerNow;
    final q = answer.query;
    final about = l.item(q.item)?.name ?? l.contact(q.contact)?.name ?? l.business(q.business)?.name;
    final money = l.money(answer.amount);
    final text = switch (q.metric) {
      Metric.gain => answer.amount < 0 ? t.answerLost(l.money(-answer.amount)) : t.answerGain(money),
      Metric.sold => answer.qty == null ? t.answerSold(money) : t.answerSoldQty(money, formatQty(answer.qty!)),
      Metric.spent => t.answerSpent(money),
      Metric.drawn => t.answerDrawn(money),
      Metric.owedToMe => t.answerOwed(money),
      Metric.iOwe => t.answerOwe(money),
      Metric.cash => t.answerCash(money),
      Metric.stock => answer.qty == null ? t.answerStockValue(money) : t.answerStock(formatQty(answer.qty!)),
      Metric.best => answer.who == null ? t.answerNone : t.answerBest(l.business(answer.who)?.name ?? '', money),
    };
    final now = {Metric.owedToMe, Metric.iOwe, Metric.cash, Metric.stock}.contains(q.metric);
    final p = answer.period;
    final when = now
        ? t.asOfToday
        : p.from == p.to
        ? context.day(p.from)
        : p.from == Period.always.from
        ? t.sinceStart
        : t.fromTo(context.date(p.from), context.date(p.to.compareTo(l.today) > 0 ? l.today : p.to));
    return Semantics(
      liveRegion: true,
      child: ANotice(calm: true, title: text, body: about == null ? when : '$about · $when'),
    );
  }
}
