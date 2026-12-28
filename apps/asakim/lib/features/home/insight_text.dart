import 'dart:async';

import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// One piece of advice in plain words, with where to act on it.
class InsightCard extends StatelessWidget {
  const InsightCard(this.i, {super.key});

  final Insight i;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final l = ledgerNow;
    final b = l.business(i.business)?.name ?? '';
    final item = l.item(i.item)?.name ?? '';
    final who = l.contact(i.contact)?.name ?? '';
    final (title, body, label, go) = switch (i.kind) {
      InsightKind.drawsMore => (
        t.iDraws,
        t.iDrawsBody(l.money(i.other), l.money(i.amount)),
        t.report,
        () => nav.navigateToReportView(),
      ),
      InsightKind.losing => (
        t.iLosing(b),
        t.iLosingBody(l.money(i.amount)),
        t.seeWhy,
        () => nav.navigateToBusinessView(id: i.business!),
      ),
      InsightKind.belowCost => (
        t.iBelow(item),
        t.iBelowBody(l.money(i.amount), l.money(i.other)),
        t.seePrice,
        () => nav.navigateToItemView(id: i.item!),
      ),
      InsightKind.overdue => (
        t.iOverdue(who, l.money(i.amount)),
        t.sinceDays(i.qty.toInt()),
        t.remind,
        () => nav.navigateToContactView(id: i.contact!),
      ),
      InsightKind.lowStock => (
        t.iLow(item, formatQty(i.qty)),
        b,
        t.seeItem,
        () => nav.navigateToItemView(id: i.item!),
      ),
      InsightKind.noCost => (
        t.iNoCost(item),
        t.iNoCostBody,
        t.seeItem,
        () => nav.navigateToItemView(id: i.item!),
      ),
      InsightKind.best => (
        t.iBest(b),
        t.iBestBody(l.money(i.amount)),
        t.seeWhy,
        () => nav.navigateToBusinessView(id: i.business!),
      ),
    };
    return ANotice(
      title: title,
      body: body,
      actions: [ALink(label, onTap: () => unawaited(go()))],
    );
  }
}
