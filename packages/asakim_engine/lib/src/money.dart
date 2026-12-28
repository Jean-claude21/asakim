/// Money is a whole number of the smallest unit of a currency. Never a decimal.
class Currency {
  const Currency(this.code, this.symbol, this.decimals);

  factory Currency.fromJson(Map<String, dynamic> j) =>
      Currency(j['code'] as String, j['symbol'] as String, j['decimals'] as int);

  final String code;
  final String symbol;
  final int decimals;

  int get unit => List.filled(decimals, 10).fold(1, (a, b) => a * b);

  /// Digits only, grouped by three with a thin space: `12 500`.
  String digits(int amount) {
    final a = amount.abs();
    final whole = (a ~/ unit).toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '\u202f');
    final rest = a % unit;
    if (decimals == 0 || rest == 0) return whole;
    return '$whole,${rest.toString().padLeft(decimals, '0')}';
  }

  /// `−12 500 F`.
  String format(int amount) => '${amount < 0 ? '−' : ''}${digits(amount)}\u00a0$symbol';

  /// Reads what a person types. Returns 0 when there is no number.
  int parse(String text) {
    final t = text.replaceAll(RegExp(r'[^\d.,]'), '').replaceAll(',', '.');
    if (t.isEmpty) return 0;
    if (decimals == 0) return int.tryParse(t.replaceAll('.', '')) ?? 0;
    final dot = t.lastIndexOf('.');
    if (dot < 0) return (int.tryParse(t) ?? 0) * unit;
    final whole = int.tryParse(t.substring(0, dot).replaceAll('.', '')) ?? 0;
    final cents = t.substring(dot + 1).padRight(decimals, '0').substring(0, decimals);
    return whole * unit + (int.tryParse(cents) ?? 0);
  }

  /// Rounds up to a price people really use.
  int niceUp(int amount) {
    if (amount <= 0) return 0;
    final v = amount / unit;
    final step = v < 1000 ? 25 : v < 10000 ? 100 : 500;
    final s = decimals == 0 ? step * unit : (v < 100 ? unit ~/ 2 : unit * 5);
    return ((amount + s - 1) ~/ s) * s;
  }
}

/// `2` or `1,5`: a quantity without a useless decimal.
String formatQty(num q) {
  if (q == q.roundToDouble()) return q.round().toString();
  return q.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceAll('.', ',');
}
