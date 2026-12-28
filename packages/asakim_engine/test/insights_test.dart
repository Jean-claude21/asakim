import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixture.dart';

void main() {
  final c = loadCatalog();
  test('price, losing, taking too much, offers', () {
    final l = Ledger()
      ..add(Kind.box, 'cash', {'opening': 0})
      ..add(Kind.business, 'jus', {'name': 'Jus', 'modules': ['stock']})
      ..add(Kind.item, 'b', {'name': 'Bissap', 'price': 500, 'cost': 300, 'opening': 100}, business: 'jus')
      ..move('sell', 'jus', '2026-12-20', {
        'lines': [{'item': 'b', 'qty': 50, 'amount': 25000}], 'amount': 25000, 'paid': 25000, 'box': 'cash', //
      })
      ..move('draw', 'jus', '2026-12-21', {'amount': 30000, 'box': 'cash'});
    for (var i = 0; i < 3; i++) {
      l.move('expense', 'jus', '2026-12-2$i', {'amount': 5000, 'paid': 5000, 'box': 'cash', 'category': 'transport'});
    }
    Advisor a() => Advisor(
      l.books, c, '2026-12-28', //
      businesses: [Business(l.recs[1])], items: [Item(l.recs[2])],
    );
    final p = a().price(Item(l.recs[2]), c.currency('XOF'));
    expect((p.cost, p.share, p.floor, p.advised), (300, 300, 600, 750));
    expect(a().insights().map((i) => i.kind), [InsightKind.drawsMore, InsightKind.losing]);
    l.add(Kind.item, 's', {'name': 'Sandale', 'price': 4000, 'nature': 'product'}, business: 'jus');
    l.move('sell', 'jus', '2026-12-28', {
      'lines': [{'item': 's', 'qty': 1, 'amount': 4000}], 'amount': 4000, 'paid': 4000, 'box': 'cash', //
    });
    final b = Advisor(l.books, c, '2026-12-28', businesses: [Business(l.recs[1])], items: [for (final r in l.recs) if (r.kind == Kind.item) Item(r)]);
    expect(b.insights().map((i) => i.kind), contains(InsightKind.noCost), reason: 'a gain without its cost is not announced as a gain');
    expect(b.isLow(Item(l.recs.firstWhere((r) => r.id == 's'))), isFalse, reason: 'never counted');
    expect(a().offer(), (business: 'jus', module: 'deliveries'));
    expect(a().offer(refused: {'jus:deliveries'}), isNull);
  });
}
