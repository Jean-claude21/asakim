import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixture.dart';

void main() {
  test('another currency keeps every figure and no count', () {
    final l = Ledger();
    final item = l.add(Kind.item, 'i', {'price': 500, 'cost': 300, 'opening': 12, 'low': 3, 'recipe': [{'item': 'x', 'qty': 2, 'amount': 0}]});
    final sale = l.move('sell', 'b', '2026-12-01', {'amount': 1500, 'paid': 1000, 'lines': [{'item': 'i', 'qty': 3, 'amount': 1500}]});
    final order = l.add(Kind.sheet, 's', {'fields': {'amount': 60000, 'size': 40, 'note': 'x'}});
    final fields = [const FieldDef({'key': 'amount', 'type': 'money'}), const FieldDef({'key': 'size', 'type': 'number'})];
    final i = rescaled(item, 1, 100).data;
    expect((i['price'], i['cost'], i['opening'], i['low']), (50000, 30000, 12, 3));
    final m = Move(rescaled(sale, 1, 100));
    expect((m.amount, m.paid, m.lines.single.amount, m.lines.single.qty), (150000, 100000, 150000, 3));
    expect(rescaled(order, 1, 100, fields: fields).data['fields'], {'amount': 6000000, 'size': 40, 'note': 'x'});
    expect(rescaled(rescaled(sale, 1, 100), 100, 1).data, sale.data);
  });
}
