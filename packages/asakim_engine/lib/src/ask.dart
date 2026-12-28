import 'package:asakim_engine/src/books.dart';
import 'package:asakim_engine/src/listen.dart';
import 'package:asakim_engine/src/text.dart';
import 'package:asakim_engine/src/time.dart';

enum Metric { gain, sold, spent, drawn, owedToMe, iOwe, cash, stock, best }

/// A question about one's own numbers. The AI may read the question; only the books answer it.
class Query {
  const Query(this.metric, {this.business, this.item, this.contact, this.period});

  static Query? fromJson(Map<String, dynamic> j, Day today, {required bool Function(String, String) knows}) {
    final m = Metric.values.where((m) => m.name == j['metric']).firstOrNull;
    if (m == null) return null;
    String? ref(String k) => j[k] is String && knows(k, j[k] as String) ? j[k] as String : null;
    final day = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    final from = j['from'];
    final to = j['to'];
    return Query(
      m,
      business: ref('business'),
      item: ref('item'),
      contact: ref('contact'),
      period: from is String && to is String && day.hasMatch(from) && day.hasMatch(to) ? Period(from, to) : null,
    );
  }

  final Metric metric;
  final String? business;
  final String? item;
  final String? contact;

  /// Null means this month.
  final Period? period;
}

bool isQuestion(String s) => RegExp(
  r"(\?|^\s*(combien|quel|quelle|qui me|qui m'|a qui|est-ce que|how much|how many|which|who owes|what)\b)",
).hasMatch(plain(s));

/// Understands the usual questions without AI.
Query? question(String s, Hearing h) {
  if (!isQuestion(s)) return null;
  final t = plain(s);
  final said = words(s);
  bool has(String r) => RegExp(r).hasMatch(t);
  String? named(Iterable<(String, String)> list) => list
      .where((x) => words(x.$2).where((w) => w.length > 2).any((w) => said.any((y) => sameWord(y, w))))
      .firstOrNull
      ?.$1;
  final item = named(h.items.map((i) => (i.rec.id, i.name)));
  final Metric? m;
  if (has(r'\b(rest|stock|left)')) {
    m = item == null ? (has('stock') ? Metric.stock : Metric.cash) : Metric.stock;
  } else if (has(r'\b(je dois|dois-je|i owe|do i owe)\b')) {
    m = Metric.iOwe;
  } else if (has(r'\b(doit|doivent|owes?)\b')) {
    m = Metric.owedToMe;
  } else if (has(r'\b(quelle activite|quel business|quelle affaire|which business)\b')) {
    m = Metric.best;
  } else if (has(r'\b(vendu|vente|ventes|vends|sold|sell|sales)\b')) {
    m = Metric.sold;
  } else if (has(r'\b(depense|depenses|spent|expenses|coute)\b')) {
    m = Metric.spent;
  } else if (has(r'\b(pris|prends|took)\b')) {
    m = Metric.drawn;
  } else if (has(r'\b(gagne|rapporte|gain|benefice|earn|earned|make|made|profit)\b')) {
    m = Metric.gain;
  } else if (has(r'\b(caisse|argent|poche|cash|money)\b')) {
    m = Metric.cash;
  } else {
    m = null;
  }
  if (m == null) return null;
  Period? p;
  if (has(r"\b(aujourd'hui|today)\b")) p = Period.day(h.today);
  if (has(r'\b(hier|yesterday)\b')) p = Period.day(addDays(h.today, -1));
  if (has(r'\b(semaine|week)\b')) {
    p = Period.week(h.today);
    if (has(r'\b(derniere|passee|last)\b')) p = p.before;
  }
  if (has(r'\b(mois (dernier|passe|d.avant)|last month)\b')) p = Period.month(h.today).before;
  if (has(r'\b(en tout|depuis le debut|ever|in total)\b')) p = Period.always;
  return Query(
    m,
    business: named(h.businesses.map((b) => (b.rec.id, b.name))),
    item: item,
    contact: named(h.contacts.map((c) => (c.rec.id, c.name))),
    period: p,
  );
}

/// The number that answers, always from the books. [Answer.who] names the best business.
class Answer {
  const Answer(this.query, this.period, {this.amount = 0, this.qty, this.who});

  factory Answer.from(Query q, Books b, Day today, {required Iterable<String> businesses}) {
    final p = q.period ?? Period.month(today);
    final r = b.report(business: q.business, period: p);
    final i = q.item == null ? null : r.items[q.item];
    switch (q.metric) {
      case Metric.gain:
        return Answer(q, p, amount: q.item == null ? r.gain : (i?.$2 ?? 0) - (i?.$3 ?? 0));
      case Metric.sold:
        return Answer(q, p, amount: q.item == null ? r.sold : i?.$2 ?? 0, qty: i?.$1);
      case Metric.spent:
        return Answer(q, p, amount: r.spent);
      case Metric.drawn:
        return Answer(q, p, amount: r.drawn);
      case Metric.owedToMe:
        return Answer(q, p, amount: q.contact == null ? b.owedToMe.fold(0, (a, d) => a + d.amount) : b.debtOf(q.contact!));
      case Metric.iOwe:
        return Answer(q, p, amount: q.contact == null ? b.iOwe.fold(0, (a, d) => a + d.amount) : b.owedTo(q.contact!));
      case Metric.cash:
        return Answer(q, p, amount: b.cash);
      case Metric.stock:
        return q.item == null
            ? Answer(q, p, amount: b.stockValue(business: q.business))
            : Answer(q, p, qty: b.stock(q.item!));
      case Metric.best:
        final by = [for (final x in businesses) (x, b.report(business: x, period: p).gain)]
          ..sort((a, c) => c.$2.compareTo(a.$2));
        return by.isEmpty ? Answer(q, p) : Answer(q, p, amount: by.first.$2, who: by.first.$1);
    }
  }

  final Query query;
  final Period period;
  final int amount;
  final num? qty;
  final String? who;
}
