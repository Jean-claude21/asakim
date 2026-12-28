import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixture.dart';

void main() {
  late Ledger l;
  setUp(() {
    l = Ledger()
      ..add(Kind.box, 'cash', {'name': 'Espèces', 'opening': 60000})
      ..add(Kind.box, 'momo', {'name': 'Mobile Money', 'opening': 40000})
      ..add(Kind.business, 'jus', {'name': 'Jus'})
      ..add(Kind.business, 'shoes', {'name': 'Chaussures'})
      ..add(Kind.business, 'sew', {'name': 'Couture'})
      ..add(Kind.contact, 'yawa', {'name': 'Yawa'})
      ..add(Kind.item, 'bissap', {'name': 'Jus de bissap', 'price': 500, 'cost': 300}, business: 'jus')
      ..add(Kind.item, 'sandal', {'name': 'Sandales', 'price': 7000, 'cost': 4500, 'opening': 6}, business: 'shoes');
  });
  Map<String, dynamic> line(String i, num q, int a) => {
    'lines': [
      {'item': i, 'qty': q, 'amount': a},
    ],
  };

  test('making then selling: the material is counted once', () {
    l
      ..move('buy', 'jus', '2026-12-01', {'amount': 24000, 'paid': 24000, 'box': 'cash', 'use': 'supply'})
      ..move('make', 'jus', '2026-12-02', line('bissap', 40, 0))
      ..move('sell', 'jus', '2026-12-03', {...line('bissap', 36, 18000), 'amount': 18000, 'paid': 18000, 'box': 'cash'});
    final r = l.books.report(business: 'jus');
    expect((r.sold, r.cost, r.spent, r.gain), (18000, 10800, 0, 7200));
    expect((r.supplied, r.absorbed), (24000, 12000));
    expect(l.books.stock('bissap'), 4);
    expect(l.books.box('cash'), 60000 - 24000 + 18000);
  });

  test('without any known cost, material is an expense', () {
    l.move('buy', 'sew', '2026-12-01', {'amount': 5000, 'paid': 5000, 'box': 'cash', 'use': 'supply'});
    expect(l.books.report(business: 'sew').gain, -5000);
  });

  test('the cost follows the last purchases, to the coin', () {
    l
      ..move('buy', 'shoes', '2026-12-01', {...line('sandal', 4, 22000), 'amount': 22000, 'paid': 12000, 'box': 'momo', 'contact': 'yawa'})
      ..move('sell', 'shoes', '2026-12-02', {...line('sandal', 10, 70000), 'amount': 70000, 'paid': 70000, 'box': 'cash'});
    final b = l.books;
    expect(b.report(business: 'shoes').cost, 6 * 4500 + 22000);
    expect(b.stock('sandal'), 0);
    expect(b.stockValue(), 0);
    expect(b.owedTo('yawa'), 10000);
  });

  test('a recipe takes its materials out of the stock', () {
    l
      ..add(Kind.item, 'sugar', {'name': 'Sucre', 'nature': 'material', 'cost': 0}, business: 'jus')
      ..add(Kind.item, 'mix', {
        'name': 'Cocktail', 'price': 800, 'batch': 10, //
        'recipe': [{'item': 'sugar', 'qty': 2}],
      }, business: 'jus')
      ..move('buy', 'jus', '2026-12-01', {...line('sugar', 10, 8000), 'amount': 8000, 'paid': 8000, 'box': 'cash'})
      ..move('make', 'jus', '2026-12-02', line('mix', 20, 0));
    final b = l.books;
    expect(b.stock('sugar'), 6);
    expect(b.unitCost('mix'), 160);
    expect(b.report(business: 'jus').gain, 0);
  });

  test('what was paid to make takes the place of the usual cost, it is not added to it', () {
    l
      ..move('make', 'jus', '2026-12-01', {...line('bissap', 20, 0), 'amount': 5000, 'paid': 5000, 'box': 'cash'})
      ..move('sell', 'jus', '2026-12-02', {...line('bissap', 20, 10000), 'amount': 10000, 'paid': 10000, 'box': 'cash'});
    final r = l.books.report(business: 'jus');
    expect((r.cost, r.gain), (5000, 5000));
    expect(l.books.box('cash'), 65000);
  });

  test('cloth bought for orders that already say their cost is counted once', () {
    l
      ..add(Kind.sheet, 'dress', {'type': 'order', 'title': 'Robe', 'stage': 'done', 'closed': 'done', 'fields': {'amount': 20000, 'cost': 8000}}, business: 'sew')
      ..move('buy', 'sew', '2026-12-01', {'amount': 8000, 'paid': 8000, 'box': 'cash', 'use': 'supply'})
      ..move('sell', 'sew', '2026-12-05', {'amount': 20000, 'paid': 20000, 'box': 'cash', 'sheet': 'dress'});
    expect(l.books.report(business: 'sew').gain, 12000);
  });

  group('orders', () {
    setUp(() {
      l
        ..add(Kind.sheet, 'robe', {
          'type': 'order', 'title': 'Robe', 'stage': 'new', //
          'fields': {'contact': 'yawa', 'amount': 15000, 'cost': 4000},
        }, business: 'sew')
        ..move('collect', 'sew', '2026-12-01', {'sheet': 'robe', 'amount': 8000, 'box': 'cash'});
    });
    test('an advance is neither a gain nor a debt', () {
      final b = l.books;
      expect(b.report().gain, 0);
      expect(b.advance('robe'), 8000);
      expect(b.owedToMe, isEmpty);
      expect(b.leftToPay('robe'), 7000);
      expect(b.box('cash'), 68000);
    });
    test('handing over makes the sale, the rest is owed', () {
      l.move('sell', 'sew', '2026-12-05', {'sheet': 'robe', 'contact': 'yawa', 'amount': 15000, 'paid': 5000, 'box': 'cash'});
      final b = l.books;
      expect(b.report().gain, 11000);
      expect(b.debtOf('yawa'), 2000);
      expect(b.leftToPay('robe'), 2000);
      expect(b.box('cash'), 73000);
    });
    test('what was bought for it replaces the estimate', () {
      l
        ..move('buy', 'sew', '2026-12-02', {'sheet': 'robe', 'amount': 6000, 'paid': 6000, 'box': 'cash'})
        ..move('sell', 'sew', '2026-12-05', {'sheet': 'robe', 'amount': 15000, 'paid': 7000, 'box': 'cash'});
      expect(l.books.report().gain, 9000);
    });
    test('once cancelled, what was bought is an expense', () {
      l.move('buy', 'sew', '2026-12-02', {'sheet': 'robe', 'amount': 6000, 'paid': 6000, 'box': 'cash'});
      expect(l.books.report().gain, 0);
      final i = l.recs.indexWhere((r) => r.id == 'robe');
      l.recs[i] = l.recs[i].put({'closed': 'cancel'});
      expect(l.books.report().gain, -6000);
    });
  });

  test('debts: opened, paid in parts, dated', () {
    l
      ..move('sell', 'jus', '2026-12-01', {...line('bissap', 4, 2000), 'amount': 2000, 'paid': 0, 'contact': 'yawa', 'due': '2026-12-10'})
      ..move('collect', 'jus', '2026-12-05', {'contact': 'yawa', 'amount': 500, 'box': 'cash'});
    final d = l.books.owedToMe.single;
    expect((d.amount, d.since, d.due), (1500, '2026-12-01', '2026-12-10'));
    l.move('collect', 'jus', '2026-12-06', {'contact': 'yawa', 'amount': 1500, 'box': 'cash'});
    expect(l.books.owedToMe, isEmpty);
  });

  test('taking for oneself is not an expense; money lent between businesses is followed', () {
    l
      ..move('draw', 'shoes', '2026-12-01', {'amount': 15000, 'box': 'cash', 'category': 'school'})
      ..move('transfer', 'shoes', '2026-12-02', {'amount': 10000, 'box': 'cash', 'toBox': 'momo', 'toBusiness': 'jus'})
      ..move('transfer', 'jus', '2026-12-03', {'amount': 4000, 'box': 'momo', 'toBusiness': 'shoes'});
    final b = l.books;
    expect(b.report().gain, 0);
    expect(b.report().drawn, 15000);
    expect(b.between, {('shoes', 'jus'): 6000});
    expect((b.box('cash'), b.box('momo')), (35000, 50000));
  });

  test('counting the box and the stock finds the gap', () {
    l
      ..move('countBox', 'jus', '2026-12-01', {'box': 'cash', 'counted': 59000})
      ..move('countItem', 'shoes', '2026-12-01', {...line('sandal', 1, 0), 'countedQty': 5});
    final b = l.books;
    expect(b.box('cash'), 59000);
    expect(b.stock('sandal'), 5);
    expect(b.report().gain, -1000 - 4500);
  });

  test('correcting an old gesture corrects everything', () {
    final m = l.move('buy', 'shoes', '2026-12-01', {...line('sandal', 4, 22000), 'amount': 22000, 'paid': 22000, 'box': 'cash'});
    l.move('sell', 'shoes', '2026-12-02', {...line('sandal', 10, 70000), 'amount': 70000, 'paid': 70000, 'box': 'cash'});
    final before = l.books.report().gain;
    l.recs[l.recs.indexOf(m)] = m.copy(deleted: true);
    expect(l.books.report().gain, before - 4 * 4500 + 22000);
    expect(l.books.stock('sandal'), -4);
    l.recs[l.recs.indexWhere((r) => r.id == m.id)] = m;
    expect(l.books.report().gain, before);
  });

  test('selling before writing the purchase keeps an honest cost', () {
    l
      ..add(Kind.item, 'bag', {'name': 'Sac', 'cost': 1000}, business: 'shoes')
      ..move('sell', 'shoes', '2026-12-01', {...line('bag', 2, 4000), 'amount': 4000, 'paid': 4000, 'box': 'cash'})
      ..move('buy', 'shoes', '2026-12-02', {...line('bag', 5, 5000), 'amount': 5000, 'paid': 5000, 'box': 'cash'});
    final b = l.books;
    expect(b.stock('bag'), 3);
    expect(b.stockValue(business: 'shoes') - 6 * 4500, 3000);
  });

  test('ten thousand gestures in less than half a second', () {
    for (var i = 0; i < 10000; i++) {
      l.move('sell', 'jus', '2026-12-01', {...line('bissap', 1, 500), 'amount': 500, 'paid': 500, 'box': 'cash'});
    }
    // The best of three: a busy machine must not decide.
    var best = 1 << 30;
    for (var i = 0; i < 3; i++) {
      final w = Stopwatch()..start();
      final b = l.books..report();
      expect(b.box('cash'), 60000 + 5000000);
      if (w.elapsedMilliseconds < best) best = w.elapsedMilliseconds;
    }
    expect(best, lessThan(500));
  });

  test('rentals keep items away', () {
    l.add(Kind.sheet, 'r', {'type': 'rental', 'stage': 'out', 'fields': line('sandal', 2, 0)}, business: 'shoes');
    expect(l.books.heldOut('sandal', (s) => s.closed == null), 2);
  });
}
