import 'package:asakim/core/ui.dart';
import 'package:asakim/features/journal/move_row.dart';
import 'package:asakim/features/log/gestures.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter/widgets.dart';

/// A cell that a spreadsheet reads as text, never as a formula.
String cell(Object? v) {
  var s = v?.toString() ?? '';
  if (v is String && s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
  return '"${s.replaceAll('"', '""')}"';
}

/// The gestures of a period, for a spreadsheet.
String exportCsv(BuildContext context, Period p) {
  final t = context.t;
  final l = ledgerNow;
  final unit = l.currency.unit;
  num whole(int v) => unit == 1 ? v : v / unit;
  final rows = [
    [t.when, t.business, t.gesture, t.what, t.person, t.amount, t.paidNow, t.itCost, t.earned, t.box],
    for (final r in l.books.moves)
      if (p.has(Move(r).day))
        [
          Move(r).day,
          l.business(r.business)?.name,
          gestureTitle(t, Move(r).type!),
          moveTitle(context, Move(r)),
          l.contact(Move(r).contact)?.name,
          whole(Move(r).amount),
          whole(Move(r).paid),
          whole(l.books.facts[r.id]?.cost ?? 0),
          whole(l.books.facts[r.id]?.gain ?? 0),
          l.box(Move(r).box)?.name,
        ],
  ];
  // The mark at the start makes Excel read the accents.
  return '\ufeff${rows.map((r) => r.map(cell).join(';')).join('\r\n')}\r\n';
}
