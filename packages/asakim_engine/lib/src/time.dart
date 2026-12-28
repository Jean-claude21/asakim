/// Days are plain `yyyy-MM-dd` texts: they sort, store and compare without time zones.
typedef Day = String;

Day dayOf(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dateOf(Day d) => DateTime.parse(d);

Day addDays(Day d, int n) {
  final x = dateOf(d);
  return dayOf(DateTime(x.year, x.month, x.day + n));
}

int daysBetween(Day a, Day b) {
  final x = dateOf(a);
  final y = dateOf(b);
  return DateTime.utc(y.year, y.month, y.day).difference(DateTime.utc(x.year, x.month, x.day)).inDays;
}

/// An inclusive range of days.
class Period {
  const Period(this.from, this.to);

  factory Period.day(Day d) => Period(d, d);

  /// The week starts on Monday.
  factory Period.week(Day d) {
    final start = addDays(d, 1 - dateOf(d).weekday);
    return Period(start, addDays(start, 6));
  }

  factory Period.month(Day d) {
    final x = dateOf(d);
    return Period(dayOf(DateTime(x.year, x.month)), dayOf(DateTime(x.year, x.month + 1, 0)));
  }

  static const Period always = Period('0000-01-01', '9999-12-31');

  final Day from;
  final Day to;

  bool has(Day d) => d.compareTo(from) >= 0 && d.compareTo(to) <= 0;

  /// The period of the same kind just before this one.
  Period get before {
    final a = dateOf(from);
    final b = dateOf(to);
    if (a.day == 1 && dayOf(DateTime(a.year, a.month + 1, 0)) == to) {
      return Period.month(dayOf(DateTime(a.year, a.month - 1)));
    }
    final n = b.difference(a).inHours ~/ 24 + 1;
    return Period(addDays(from, -n), addDays(from, -1));
  }
}
