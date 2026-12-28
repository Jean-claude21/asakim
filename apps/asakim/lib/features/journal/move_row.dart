import 'dart:async';

import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/log/gestures.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// What a gesture is called in a list.
String moveTitle(BuildContext context, Move m) {
  final l = ledgerNow;
  final names = [
    for (final x in m.lines)
      if (l.item(x.item) case final Item i) x.qty == 1 ? i.name : '${formatQty(x.qty)} ${i.name}',
  ];
  if (names.isNotEmpty) return names.join(', ');
  if (m.label.isNotEmpty) return m.label;
  if (m.sheet != null && l.notebook.find(m.sheet) != null) return Sheet(l.notebook.find(m.sheet)!).title;
  if (m.category != null) return context.own(l.catalog.categoryLabel(m.category!));
  return gestureTitle(context.t, m.type!);
}

/// The money that moved, with its direction.
(String?, Color?) moveValue(Move m) {
  final l = ledgerNow;
  final sp = m.rec.space;
  return switch (m.type!) {
    MoveType.sell || MoveType.collect || MoveType.put => ('+${l.money(m.amount, sp)}', null),
    MoveType.buy || MoveType.pay || MoveType.expense || MoveType.draw => ('−${l.money(m.amount, sp)}', Tone.soft),
    MoveType.make => (m.amount > 0 ? '−${l.money(m.amount, sp)}' : null, Tone.soft),
    MoveType.countItem => (formatQty(m.countedQty), Tone.soft),
    MoveType.countBox => (l.money(m.counted, sp), Tone.soft),
    MoveType.transfer || MoveType.openDebt => (l.money(m.amount, sp), Tone.soft),
  };
}

class MoveRow extends StatelessWidget {
  const MoveRow(this.m, {this.withBusiness = false, super.key});

  final Move m;
  final bool withBusiness;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final l = ledgerNow;
    final (value, color) = moveValue(m);
    final owes = {MoveType.sell, MoveType.buy, MoveType.expense}.contains(m.type) && m.paid < m.amount && m.sheet == null;
    return ARow(
      title: moveTitle(context, m),
      sub: [
        gestureTitle(t, m.type!),
        if (withBusiness) l.business(m.rec.business)?.name,
        l.contact(m.contact)?.name,
        m.rec.author,
      ].whereType<String>().where((x) => x.isNotEmpty).join(' · '),
      leading: Icon(gestureIcon(m.type!), color: Tone.soft),
      value: value,
      valueColor: color,
      valueSub: owes ? t.unpaidShort(l.money(m.amount - m.paid, m.rec.space)) : null,
      onTap: () => unawaited(nav.navigateToMoveView(id: m.rec.id)),
    );
  }
}
