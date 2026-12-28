import 'dart:math';

import 'package:asakim_engine/src/records.dart';
import 'package:asakim_engine/src/time.dart';

/// What one gesture changed, for one business.
class Fact {
  Fact(this.move, this.business, this.day);

  final Rec move;
  final String? business;
  final Day day;
  int sold = 0;
  int cost = 0;
  int spent = 0;
  int lost = 0;
  int drawn = 0;
  int put = 0;

  /// Bought to make things, and what the things made took from it.
  int supplied = 0;
  int absorbed = 0;

  /// By item: quantity sold, amount, cost.
  final Map<String, (num, int, int)> items = {};

  int get gain => sold - cost - spent - lost;
}

/// The sums of a period.
class Report {
  int sold = 0;
  int cost = 0;
  int spent = 0;
  int lost = 0;
  int drawn = 0;
  int put = 0;
  int supplied = 0;
  int absorbed = 0;
  int moves = 0;
  final Map<String, int> categories = {};
  final Map<String, (num, int, int)> items = {};
  final Map<Day, int> days = {};

  int get gain => sold - cost - spent - lost;
}

/// Money someone owes, or that is owed to someone.
class Debt {
  Debt(this.key, this.contact, this.sheet);

  final String key;
  final String? contact;
  final String? sheet;
  int amount = 0;

  /// The day it became more than zero.
  Day? since;
  Day? due;
  final Set<String> businesses = {};
}

class _Stock {
  num qty = 0;
  int value = 0;
  double unit = 0;
}

/// Replays every gesture in order. Nothing here is stored: correcting an old gesture corrects everything.
class Books {
  Books(Iterable<Rec> records) {
    for (final r in records) {
      if (r.deleted) continue;
      switch (r.kind) {
        case Kind.item:
          _items[r.id] = Item(r);
        case Kind.box:
          _boxes[r.id] = CashBox(r).opening;
        case Kind.sheet:
          _sheets[r.id] = Sheet(r);
        case Kind.move:
          if (Move(r).type != null) _moves.add(r);
        default:
      }
    }
    for (final e in _items.entries) {
      final s = _stock[e.key] = _Stock();
      final i = e.value;
      s.unit = i.cost.toDouble();
      if (i.tracked && i.opening > 0) {
        _counted.add(e.key);
        s
          ..qty = i.opening
          ..value = (i.cost * i.opening).round();
      }
      if (i.cost > 0 || i.recipe.isNotEmpty) {
        final b = i.rec.business;
        if (b != null) _costed.add(b);
      }
    }
    // An order that says what it costs already counts its material.
    for (final s in _sheets.values) {
      if (s.cost > 0 && s.rec.business != null) _costed.add(s.rec.business!);
    }
    _moves.sort((a, b) {
      final x = Move(a);
      final y = Move(b);
      final d = x.day.compareTo(y.day);
      if (d != 0) return d;
      final t = x.at.compareTo(y.at);
      return t != 0 ? t : a.id.compareTo(b.id);
    });
    for (final m in _moves) {
      if (Move(m).type == MoveType.sell && Move(m).sheet != null) _billed.add(Move(m).sheet!);
    }
    for (final m in _moves) {
      if (const {MoveType.buy, MoveType.make, MoveType.countItem}.contains(Move(m).type)) {
        _counted.addAll(Move(m).lines.map((l) => l.item));
      }
      _apply(Move(m));
    }
    _settle();
  }

  final Map<String, Item> _items = {};
  final Map<String, Sheet> _sheets = {};
  final Map<String, int> _boxes = {};
  final Map<String, _Stock> _stock = {};
  final List<Rec> _moves = [];
  final Set<String> _costed = {};
  final Set<String> _billed = {};
  final Set<String> _counted = {};
  final Map<String, int> _advances = {};
  final Map<String, int> _wip = {};
  final Map<String, Debt> _owedToMe = {};
  final Map<String, Debt> _iOwe = {};
  final Map<(String, String), int> _between = {};
  final Map<String, Fact> facts = {};

  /// Oldest first.
  List<Rec> get moves => _moves;

  int box(String id) => _boxes[id] ?? 0;
  int get cash => _boxes.values.fold(0, (a, b) => a + b);
  num stock(String item) => _stock[item]?.qty ?? 0;

  /// Whether the person ever said how many there are. Otherwise what is left means nothing.
  bool counted(String item) => _counted.contains(item);
  int unitCost(String item) => _stock[item]?.unit.round() ?? 0;
  int stockValue({String? business}) => _stock.entries
      .where((e) => business == null || _items[e.key]?.rec.business == business)
      .fold(0, (a, e) => a + max(0, e.value.value));

  /// Money already received for something not delivered yet.
  int advance(String sheet) => _advances[sheet] ?? 0;
  bool billed(String sheet) => _billed.contains(sheet);

  /// What was bought for a piece of work still open.
  int spentOn(String sheet) => _wip[sheet] ?? 0;

  /// What is left to pay on a sheet, delivered or not.
  int leftToPay(String sheet) {
    final s = _sheets[sheet];
    if (s == null) return 0;
    var total = s.amount;
    var paid = 0;
    for (final r in _moves) {
      final m = Move(r);
      if (m.sheet != sheet) continue;
      if (m.type == MoveType.sell) {
        total = m.amount;
        paid += m.paid;
      } else if (m.type == MoveType.collect) {
        paid += m.amount;
      }
    }
    return total - paid;
  }

  List<Debt> get owedToMe => _open(_owedToMe);
  List<Debt> get iOwe => _open(_iOwe);

  List<Debt> _open(Map<String, Debt> m) =>
      m.values.where((d) => d.amount > 0).toList()..sort((a, b) => b.amount.compareTo(a.amount));

  int debtOf(String contact) => max(0, _owedToMe[contact]?.amount ?? 0);
  int owedTo(String contact) => max(0, _iOwe[contact]?.amount ?? 0);

  /// What [to] still owes [from], both being businesses of the same person.
  Map<(String, String), int> get between => {
    for (final e in _between.entries)
      if (e.value > 0) e.key: e.value,
  };

  /// How many units are out on open sheets that hold items, such as rentals.
  num heldOut(String item, bool Function(Sheet) holds) {
    num n = 0;
    for (final s in _sheets.values) {
      if (!holds(s)) continue;
      for (final l in linesOf(s.fields['lines'])) {
        if (l.item == item) n += l.qty;
      }
    }
    return n;
  }

  Report report({String? business, Period period = Period.always}) {
    final r = Report();
    for (final f in facts.values) {
      if (business != null && f.business != business) continue;
      if (!period.has(f.day)) continue;
      r
        ..moves += 1
        ..sold += f.sold
        ..cost += f.cost
        ..spent += f.spent
        ..lost += f.lost
        ..drawn += f.drawn
        ..put += f.put
        ..supplied += f.supplied
        ..absorbed += f.absorbed;
      if (f.spent != 0) {
        final c = Move(f.move).category ?? 'other';
        r.categories[c] = (r.categories[c] ?? 0) + f.spent;
      }
      for (final e in f.items.entries) {
        final (q, a, c) = r.items[e.key] ?? (0, 0, 0);
        r.items[e.key] = (q + e.value.$1, a + e.value.$2, c + e.value.$3);
      }
      if (f.gain != 0) r.days[f.day] = (r.days[f.day] ?? 0) + f.gain;
    }
    return r;
  }

  void _cash(String? box, int amount) {
    if (box != null && amount != 0) _boxes[box] = (_boxes[box] ?? 0) + amount;
  }

  /// Takes [qty] out of the stock and gives what it had cost.
  int _take(String id, num qty) {
    final i = _items[id];
    final s = _stock[id];
    if (i == null || s == null) return 0;
    if (!i.tracked) return (i.cost * qty).round();
    int cost;
    if (s.qty <= 0) {
      cost = (s.unit * qty).round();
    } else if (qty < s.qty) {
      cost = (s.value * qty / s.qty).round();
    } else {
      cost = s.value + (s.unit * (qty - s.qty)).round();
    }
    s
      ..qty -= qty
      ..value = max(0, s.value - cost);
    if (s.qty <= 0) s.value = 0;
    return cost;
  }

  void _give(String id, num qty, int value) {
    final s = _stock[id];
    if (s == null || qty <= 0) return;
    final had = max<num>(0, s.qty);
    // Units already sold before they were written in count at the new price from now on.
    final kept = s.qty < 0 ? max<num>(0, s.qty + qty) : qty;
    s
      ..qty += qty
      ..value += (value * kept / qty).round()
      ..unit = (had + kept) > 0 && s.value > 0 ? s.value / (had + kept) : value / qty;
  }

  void _debt(Map<String, Debt> book, String key, String? contact, String? sheet, int amount, Move m) {
    if (amount == 0) return;
    final d = book.putIfAbsent(key, () => Debt(key, contact, sheet));
    final was = d.amount;
    d.amount += amount;
    if (was <= 0 && d.amount > 0) d.since = m.day;
    if (d.amount <= 0) {
      d
        ..since = null
        ..due = null;
    } else if (amount > 0 && m.due != null) {
      d.due = m.due;
    }
    if (m.rec.business != null) d.businesses.add(m.rec.business!);
  }

  void _apply(Move m) {
    final id = m.rec.id;
    final b = m.rec.business;
    final f = facts[id] = Fact(m.rec, b, m.day);
    final who = m.contact ?? (m.sheet == null ? null : _sheets[m.sheet]?.contact);
    final key = who ?? (m.sheet == null ? 'nobody:$b' : 'sheet:${m.sheet}');
    switch (m.type!) {
      case MoveType.sell:
        f.sold = m.amount;
        for (final l in m.lines) {
          final cost = _take(l.item, l.qty);
          f.cost += cost;
          if (_items[l.item]?.nature == 'service') f.absorbed += cost;
          f.items[l.item] = (l.qty, l.amount, cost);
        }
        final s = m.sheet == null ? null : _sheets[m.sheet];
        if (s != null) {
          final linked = _wip.remove(m.sheet) ?? 0;
          f.cost += linked > 0 ? linked : s.cost;
          if (linked == 0) f.absorbed += s.cost;
        }
        _cash(m.box, m.paid);
        _debt(_owedToMe, key, who, m.sheet, m.amount - m.paid, m);
      case MoveType.buy:
        if (m.lines.isNotEmpty) {
          final given = m.lines.fold(0, (a, l) => a + l.amount);
          for (final l in m.lines) {
            final v = given > 0 ? l.amount : (m.amount / m.lines.length).round();
            if (_items[l.item]?.tracked ?? false) {
              _give(l.item, l.qty, v);
            } else {
              f.spent += v;
            }
          }
        } else if (m.sheet != null) {
          _wip[m.sheet!] = (_wip[m.sheet!] ?? 0) + m.amount;
        } else if (m.use == 'supply' && _costed.contains(b)) {
          f.supplied = m.amount;
        } else {
          f.spent = m.amount;
        }
        _cash(m.box, -m.paid);
        _debt(_iOwe, key, who, m.sheet, m.amount - m.paid, m);
      case MoveType.make:
        for (final l in m.lines) {
          final i = _items[l.item];
          if (i == null) continue;
          var value = 0;
          if (i.recipe.isNotEmpty) {
            for (final r in i.recipe) {
              value += _take(r.item, r.qty * l.qty / (i.batch <= 0 ? 1 : i.batch));
            }
          } else if (m.amount == 0) {
            // What was really paid for it, when it is said, takes the place of the usual cost.
            value = (i.cost * l.qty).round();
            f.absorbed += value;
          }
          _give(l.item, l.qty, value + (m.amount / m.lines.length).round());
        }
        _cash(m.box, -m.paid);
      case MoveType.expense:
        f.spent = m.amount;
        _cash(m.box, -m.paid);
        _debt(_iOwe, key, who, m.sheet, m.amount - m.paid, m);
      case MoveType.collect:
        _cash(m.box, m.amount);
        if (m.sheet != null && !_billed.contains(m.sheet)) {
          _advances[m.sheet!] = (_advances[m.sheet!] ?? 0) + m.amount;
        } else {
          _debt(_owedToMe, key, who, m.sheet, -m.amount, m);
        }
      case MoveType.pay:
        _cash(m.box, -m.amount);
        _debt(_iOwe, key, who, m.sheet, -m.amount, m);
      case MoveType.draw:
        f.drawn = m.amount;
        _cash(m.box, -m.amount);
      case MoveType.put:
        f.put = m.amount;
        _cash(m.box, m.amount);
      case MoveType.transfer:
        _cash(m.box, -m.amount);
        _cash(m.toBox ?? m.box, m.amount);
        final to = m.toBusiness;
        if (b != null && to != null && to != b) {
          final back = _between[(to, b)] ?? 0;
          final repaid = min(back, m.amount);
          _between[(to, b)] = back - repaid;
          _between[(b, to)] = (_between[(b, to)] ?? 0) + m.amount - repaid;
        }
      case MoveType.countBox:
        final gap = m.counted - box(m.box ?? '');
        _cash(m.box, gap);
        f.lost = -gap;
      case MoveType.countItem:
        for (final l in m.lines) {
          final s = _stock[l.item];
          if (s == null) continue;
          final gap = m.countedQty - s.qty;
          if (gap < 0) {
            f.lost += _take(l.item, -gap);
          } else if (gap > 0) {
            final v = (s.unit * gap).round();
            _give(l.item, gap, v);
            f.lost -= v;
          }
        }
      case MoveType.openDebt:
        _debt(m.iOwe ? _iOwe : _owedToMe, key, who, null, m.amount, m);
    }
  }

  /// What was bought for work that was dropped, or bought after the delivery, becomes an expense.
  void _settle() {
    for (final sheet in _wip.keys.toList()) {
      final s = _sheets[sheet];
      if (s != null && s.closed != 'cancel' && !_billed.contains(sheet)) continue;
      final f = facts.values.lastWhere((f) => Move(f.move).sheet == sheet && Move(f.move).type == MoveType.buy);
      f.spent += _wip.remove(sheet)!;
    }
  }
}
