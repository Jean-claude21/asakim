import 'dart:async';

import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// A piece of work in a list: what, for whom, when, and what is left to pay.
class SheetRow extends StatelessWidget {
  const SheetRow(this.s, {this.withBusiness = false, this.withDay = true, super.key});

  final Sheet s;
  final bool withBusiness;

  /// Off under a heading that already says the day.
  final bool withDay;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final l = ledgerNow;
    final type = l.typeOf(s);
    final late = s.closed == null && s.due != null && s.due!.compareTo(l.today) < 0;
    final books = l.booksOf(s.rec.business);
    final left = s.amount == 0
        ? 0
        : books.billed(s.rec.id)
        ? books.leftToPay(s.rec.id)
        : s.amount - books.advance(s.rec.id);
    final time = s.fields['time'] as String?;
    final when = [if (withDay && s.due != null) context.day(s.due!), ?time].join(' ');
    return ARow(
      title: s.title.isEmpty ? context.own(type?.label) : s.title,
      sub: [
        if (withBusiness) l.business(s.rec.business)?.name,
        l.contact(s.contact)?.name,
        if ((type?.stages.length ?? 0) > 3 || s.closed != null) context.own(type?.stage(s.stage)?.label),
      ].whereType<String>().where((x) => x.isNotEmpty).join(' · '),
      leading: Icon(iconOf(type?.icon ?? 'list'), color: Tone.brand),
      value: s.due == null
          ? (left > 0 ? l.money(left, s.rec.space) : null)
          : when.isEmpty
          ? null
          : when,
      valueColor: late ? Tone.bad : null,
      valueSub: s.due != null && left > 0 && s.closed != 'cancel' ? t.leftShort(l.money(left, s.rec.space)) : null,
      onTap: () => unawaited(nav.navigateToSheetView(id: s.rec.id)),
    );
  }
}
