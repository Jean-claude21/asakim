import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixture.dart';

void main() {
  final cat = loadCatalog();
  late Map<String, Rec> db;
  late Clerk c;
  void save(List<Rec> r) {
    for (final x in r) {
      db[x.id] = x;
    }
  }

  Books books() => Books(db.values);
  Iterable<Rec> kind(String k) => db.values.where((r) => r.kind == k && !r.deleted);

  setUp(() {
    db = {};
    c = Clerk(space: 's', today: '2026-12-28', find: (id) => db[id]);
    save([Rec(id: 'cash', kind: Kind.box, space: 's', data: {'opening': 10000})]);
  });

  test('every trade runs a whole day with the same engine', () {
    for (final t in cat.trades) {
      db.removeWhere((_, r) => r.kind != Kind.box);
      final b = c.business(t, 'X', t.modules);
      save([b]);
      final setup = Setup(cat, Business(b));
      save([c.item(b.id, 'Chose', price: 1000, cost: 400, opening: 10, nature: t.nature)]);
      final item = kind(Kind.item).single;
      save(c.commit(Draft(type: MoveType.sell, business: b.id, lines: [Line(item: item.id, qty: 2, amount: 2000)], amount: 2000, box: 'cash')));
      expect(books().report(business: b.id).gain, 1200, reason: t.key);
      for (final type in setup.sheets) {
        final fields = {'amount': 5000, 'contact': null, 'due': '2026-12-30'};
        save(c.sheet(type, b.id, 'Travail', fields, newContact: 'Adjo', advance: type.bills ? 2000 : 0, box: 'cash'));
        var s = kind(Kind.sheet).last;
        while (Sheet(s).closed == null && type.next(Sheet(s).stage) != null) {
          final to = type.next(Sheet(s).stage)!;
          save(c.stage(s, type, to, paid: to.end == 'done' && type.bills ? 1000 : 0, box: 'cash'));
          s = db[s.id]!;
        }
        if (type.bills) {
          expect(books().leftToPay(s.id), 2000, reason: '${t.key}/${type.key}');
          save(c.reopen(s, type, db.values.toList()));
          expect(books().billed(s.id), isFalse);
          expect(books().advance(s.id), 2000);
          save(c.stage(db[s.id]!, type, type.stages.firstWhere((x) => x.end == 'done'), paid: 3000, box: 'cash'));
          expect(books().leftToPay(s.id), 0);
        }
      }
    }
  });

  test('a new contact and a new item come with the gesture', () {
    save([c.business(cat.trades.first, 'Jus', const [])]);
    final b = kind(Kind.business).single.id;
    save(c.commit(Draft(type: MoveType.sell, business: b, newItem: 'Ananas', newQty: 4, amount: 2000, credit: true, newContact: 'Yawa', due: '2026-12-29')));
    final i = Item(kind(Kind.item).single);
    final w = Contact(kind(Kind.contact).single);
    expect((i.name, i.price), ('Ananas', 500));
    expect(w.businesses, [b]);
    expect(books().debtOf(w.rec.id), 2000);
    save(c.commit(Draft(type: MoveType.collect, business: b, contact: w.rec.id, amount: 2000, box: 'cash')));
    expect(books().owedToMe, isEmpty);
    expect(books().box('cash'), 12000);
  });

  test('a shared expense adds up, even partly paid', () {
    save(c.share(Draft(type: MoveType.expense, amount: 10000, paid: 6000, box: 'cash', newContact: 'Bailleur'), {'a': 3334, 'b': 3333, 'c': 3333}));
    final b = books();
    expect(b.report().spent, 10000);
    expect(b.box('cash'), 4000);
    expect(b.iOwe.single.amount, 4000);
  });

  test('correcting keeps the same gesture', () {
    save([c.business(cat.trades.first, 'Jus', const [])]);
    final b = kind(Kind.business).single.id;
    save(c.commit(Draft(type: MoveType.expense, business: b, amount: 500, box: 'cash', label: 'Glace')));
    final m = kind(Kind.move).single;
    final d = Draft.of(Move(m))
      ..amount = 700
      ..paid = null;
    save(c.commit(d));
    expect(kind(Kind.move).length, 1);
    expect((books().report().spent, books().box('cash')), (700, 9300));
  });
}
