import 'dart:math';

import 'package:asakim_engine/src/books.dart';
import 'package:asakim_engine/src/catalog.dart';
import 'package:asakim_engine/src/money.dart';
import 'package:asakim_engine/src/records.dart';
import 'package:asakim_engine/src/time.dart';

enum InsightKind { drawsMore, losing, belowCost, overdue, lowStock, noCost, best }

/// One useful thing to know. The screen writes the sentence.
class Insight {
  const Insight(this.kind, {this.business, this.item, this.contact, this.amount = 0, this.other = 0, this.qty = 0});

  final InsightKind kind;
  final String? business;
  final String? item;
  final String? contact;
  final int amount;
  final int other;
  final num qty;
}

/// What a price must cover.
class PriceAdvice {
  const PriceAdvice({required this.cost, required this.share, required this.floor, required this.advised, required this.sold});

  final int cost;

  /// The part of the other expenses each unit carries.
  final int share;

  /// Below this price, money is lost.
  final int floor;
  final int advised;
  final num sold;
}

class Advisor {
  Advisor(this.books, this.catalog, this.today, {required this.businesses, required this.items});

  final Books books;
  final Catalog catalog;
  final Day today;
  final List<Business> businesses;
  final List<Item> items;

  /// The most useful first.
  List<Insight> insights() {
    final month = Period.month(today);
    final all = books.report(period: month);
    final out = <Insight>[];
    if (all.drawn > max(0, all.gain) && all.drawn > 0 && all.sold > 0) {
      out.add(Insight(InsightKind.drawsMore, amount: all.gain, other: all.drawn));
    }
    final by = [
      for (final b in businesses)
        if (!b.archived) (b.rec.id, books.report(business: b.rec.id, period: month)),
    ]..sort((a, b) => a.$2.gain.compareTo(b.$2.gain));
    for (final (id, r) in by) {
      if (r.gain < 0) out.add(Insight(InsightKind.losing, business: id, amount: -r.gain));
    }
    for (final i in items) {
      final cost = books.unitCost(i.rec.id);
      if (i.price > 0 && cost > i.price) {
        out.add(Insight(InsightKind.belowCost, item: i.rec.id, business: i.rec.business, amount: i.price, other: cost));
      }
    }
    for (final i in items) {
      // Without a cost, the whole price would look like a gain.
      final sold = all.items[i.rec.id]?.$2 ?? 0;
      if (i.nature == 'product' && sold > 0 && books.unitCost(i.rec.id) == 0) {
        out.add(Insight(InsightKind.noCost, item: i.rec.id, business: i.rec.business, amount: sold));
      }
    }
    for (final d in books.owedToMe) {
      final late = d.due != null ? daysBetween(d.due!, today) : daysBetween(d.since ?? today, today) - 14;
      if (d.contact != null && late > 0) {
        out.add(Insight(InsightKind.overdue, contact: d.contact, amount: d.amount, qty: daysBetween(d.since ?? today, today)));
      }
    }
    for (final i in items) {
      if (isLow(i)) out.add(Insight(InsightKind.lowStock, item: i.rec.id, business: i.rec.business, qty: books.stock(i.rec.id)));
    }
    if (by.length > 1 && by.last.$2.gain > 0) {
      out.add(Insight(InsightKind.best, business: by.last.$1, amount: by.last.$2.gain));
    }
    return out;
  }

  /// Low when under the person's own limit, or under three days of recent sales.
  bool isLow(Item i) {
    if (!i.tracked || i.rec.business == null || !books.counted(i.rec.id)) return false;
    final b = businesses.where((b) => b.rec.id == i.rec.business).firstOrNull;
    if (b == null || !b.has('stock')) return false;
    final left = books.stock(i.rec.id);
    if (i.low > 0) return left <= i.low;
    final sold = _sold(i.rec.id, 14);
    return sold > 0 && left <= sold / 14 * 3;
  }

  num _sold(String item, int days) {
    final p = Period(addDays(today, 1 - days), today);
    return books.report(period: p).items[item]?.$1 ?? 0;
  }

  PriceAdvice price(Item i, Currency currency) {
    final p = Period(addDays(today, -29), today);
    final r = books.report(business: i.rec.business, period: p);
    final cost = books.unitCost(i.rec.id);
    // Expenses weigh on each item by what it brings in.
    final mine = r.items[i.rec.id];
    var share = 0;
    if (mine != null && mine.$1 > 0 && r.sold > 0) {
      share = ((r.spent + max(0, r.lost)) * (mine.$2 / r.sold) / mine.$1).round();
    }
    final floor = cost + share;
    return PriceAdvice(
      cost: cost,
      share: share,
      floor: floor,
      advised: currency.niceUp((floor * 1.25).round()),
      sold: mine?.$1 ?? 0,
    );
  }

  /// A module that would help now, by simple rules read from the catalog.
  ({String business, String module})? offer({Set<String> refused = const {}}) {
    for (final b in businesses) {
      if (b.archived) continue;
      for (final o in catalog.offers) {
        final m = o['module'] as String;
        if (b.has(m) || refused.contains('${b.rec.id}:$m')) continue;
        if (_metric(o['metric'] as String, b.rec.id) >= (o['min'] as int)) return (business: b.rec.id, module: m);
      }
    }
    return null;
  }

  int _metric(String name, String business) => books.moves.where((r) {
    if (r.business != business) return false;
    final m = Move(r);
    return switch (name) {
      'advances' => m.type == MoveType.collect && m.sheet == null && m.contact != null,
      'itemBuys' => m.type == MoveType.buy && m.lines.isNotEmpty,
      'supplies' => m.type == MoveType.buy && m.use == 'supply',
      // Any other name is a category of expense.
      _ => m.type == MoveType.expense && m.category == name,
    };
  }).length;
}
