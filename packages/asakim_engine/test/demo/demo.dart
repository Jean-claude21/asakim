// An example printed for people, not code of the engine.
// ignore_for_file: avoid_redundant_argument_values
// Prints the ledger of Afi, an invented person with four businesses and two months of gestures.
// Usage, from packages/asakim_engine: dart run test/demo/demo.dart <space id> > demo.json
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:asakim_engine/asakim_engine.dart';

void main(List<String> args) {
  final space = args.first;
  final catalog = Catalog((jsonDecode(File('data/catalog.json').readAsStringSync()) as Map).cast<String, dynamic>());
  final now = DateTime.now();
  Day ago(int n) => dayOf(DateTime(now.year, now.month, now.day - n));
  final recs = <String, Rec>{};
  Clerk at(int n) => Clerk(space: space, today: ago(n), find: (id) => recs[id]);
  List<Rec> keep(List<Rec> l) {
    for (final r in l) {
      recs[r.id] = r;
    }
    return l;
  }

  Rec one(Rec r) => keep([r]).single;
  final dice = Random(7);

  one(Rec(id: 'settings-$space', kind: Kind.settings, space: space, data: const {'name': 'Afi', 'currency': 'XOF'}));
  final c = at(60);
  var order = 0;
  Rec open(String trade, String name, List<String> modules) =>
      one(c.business(catalog.trades.firstWhere((t) => t.key == trade), name, modules).put({'order': order++}));
  final juice = open('drinks', 'Jus Afi', ['making', 'stock', 'deliveries']).id;
  final sewing = open('sewing', 'Couture', ['orders', 'visits', 'tasks']).id;
  final shoes = open('resale', 'Chaussures', ['stock']).id;
  final chairs = open('hire', 'Chaises à louer', ['rentals', 'places']).id;

  final cash = one(c.box('Espèces', 'cash', 60000).put({'order': 0})).id;
  final mobile = one(c.box('Mobile Money', 'mobile', 25000).put({'order': 1})).id;

  final yawa = one(c.contact('Yawa', business: juice)).id;
  final ama = one(c.contact('Ama', business: sewing)).id;
  final essi = one(c.contact('Essi', business: sewing)).id;
  final kodjo = one(c.contact('Kodjo', business: shoes)).id;
  final parish = one(c.contact('Chorale Sainte-Anne', business: chairs)).id;
  final dede = one(c.contact('Dédé tissus', supplier: true, business: sewing)).id;
  final wholesale = one(c.contact('Grossiste du marché', supplier: true, business: shoes)).id;

  final bissap = one(c.item(juice, 'Bissap', price: 500, cost: 210, opening: 20)).id;
  final ginger = one(c.item(juice, 'Gingembre', price: 500, cost: 240, opening: 12)).id;
  final sandals = one(c.item(shoes, 'Sandales', price: 6500, cost: 4200, opening: 14)).id;
  final sneakers = one(c.item(shoes, 'Baskets', price: 12000, cost: 8500, opening: 8)).id;
  final chair = one(c.item(chairs, 'Chaise', price: 100, opening: 120)).id;

  void log(int n, Draft d) => keep(at(n).commit(d));
  Draft sell(String b, String item, num qty, int amount, {bool credit = false, String? who, Day? due, String? box}) =>
      Draft(
        type: MoveType.sell,
        business: b,
        lines: [Line(item: item, qty: qty, amount: amount)],
        amount: amount,
        credit: credit,
        contact: who,
        due: due,
        box: box ?? (dice.nextInt(3) == 0 ? mobile : cash),
      );

  for (var n = 56; n >= 0; n--) {
    if (n % 7 == 0) {
      log(
        n,
        Draft(
          type: MoveType.make,
          business: juice,
          lines: [Line(item: bissap, qty: 24, amount: 0)],
          amount: 5000,
          box: cash,
        ),
      );
      log(
        n,
        Draft(
          type: MoveType.make,
          business: juice,
          lines: [Line(item: ginger, qty: 12, amount: 0)],
          amount: 2900,
          box: cash,
        ),
      );
    }
    if (n % 7 != 0) {
      final q = 3 + dice.nextInt(4);
      log(n, sell(juice, bissap, q, q * 500));
      final g = 1 + dice.nextInt(3);
      log(n, sell(juice, ginger, g, g * 500));
    }
    if (n % 5 == 2) log(n, sell(shoes, sandals, 1, 6500));
    if (n % 13 == 5) log(n, sell(shoes, sneakers, 1, 12000));
    if (n % 7 == 3) {
      log(
        n,
        Draft(
          type: MoveType.expense,
          business: juice,
          amount: 1000,
          category: 'transport',
          label: 'Livraisons',
          box: cash,
        ),
      );
    }
    if (n % 6 == 1) log(n, Draft(type: MoveType.draw, business: juice, amount: 3000, category: 'food', box: cash));
    if (n % 28 == 14) {
      log(
        n,
        Draft(
          type: MoveType.expense,
          business: shoes,
          amount: 15000,
          category: 'rent',
          label: 'Place au marché',
          box: mobile,
        ),
      );
    }
    if (n % 28 == 10) {
      log(n, Draft(type: MoveType.draw, business: sewing, amount: 12000, category: 'school', box: mobile));
    }
  }
  log(
    12,
    Draft(
      type: MoveType.buy,
      business: shoes,
      lines: [Line(item: sandals, qty: 10, amount: 42000)],
      amount: 42000,
      paid: 30000,
      contact: wholesale,
      due: ago(-6),
      box: cash,
    ),
  );
  log(3, sell(juice, bissap, 6, 3000, credit: true, who: yawa, due: ago(1)));
  log(8, sell(shoes, sandals, 1, 6500, credit: true, who: kodjo, due: ago(-2)));

  final types = {for (final t in catalog.sheetTypes) t.key: t};
  final orders = Setup(catalog, Business(recs[sewing]!)).type('order')!;
  // Finished dresses, each stage in its day.
  for (final (n, who, title, amount, cost) in [
    (50, essi, 'Robe en pagne', 18000, 6500),
    (38, ama, 'Tenue de fête', 25000, 9000),
    (24, essi, 'Deux jupes', 14000, 5000),
  ]) {
    var s = keep(
      at(n).commit(
        Draft(
          type: MoveType.sell,
          business: sewing,
          order: true,
          label: title,
          amount: amount,
          cost: cost,
          paid: amount ~/ 2,
          contact: who,
          box: cash,
        ),
      ),
    ).firstWhere((r) => r.kind == Kind.sheet);
    for (final (d, key) in [(n - 2, 'cut'), (n - 4, 'sewn'), (n - 6, 'ready')]) {
      s = keep(at(d).stage(s, orders, orders.stages.firstWhere((x) => x.key == key))).first;
    }
    keep(
      at(n - 7)
          .stage(s, orders, orders.stages.firstWhere((x) => x.key == 'done'), paid: amount - amount ~/ 2, box: cash),
    );
  }
  final open1 = keep(
    at(5).commit(
      Draft(
        type: MoveType.sell,
        business: sewing,
        order: true,
        label: 'Robe du Nouvel An',
        amount: 22000,
        cost: 8000,
        paid: 10000,
        contact: ama,
        due: ago(-1),
        box: mobile,
      ),
    ),
  ).firstWhere((r) => r.kind == Kind.sheet);
  keep(at(2).stage(open1, orders, orders.stages.firstWhere((x) => x.key == 'cut')));
  one(at(2).note(open1, text: 'Manches trois quarts, ceinture dans le même tissu.'));
  log(
    4,
    Draft(
      type: MoveType.buy,
      business: sewing,
      amount: 8000,
      credit: true,
      contact: dede,
      due: ago(-4),
      use: 'supply', label: 'Pagne, 6 yards',
      box: cash,
    ),
  );

  Map<String, dynamic> lines(int qty, int amount) => {
    'lines': [Line(item: chair, qty: qty, amount: amount).toJson()],
    'amount': amount,
  };
  final rentals = types['rental']!;
  var out = keep(
    at(20).sheet(rentals, chairs, 'Mariage', {'contact': parish, 'start': ago(20), 'end': ago(18), ...lines(80, 8000)}),
  ).last;
  out = keep(at(20).stage(out, rentals, rentals.stages.firstWhere((x) => x.key == 'out'))).first;
  keep(at(18).stage(out, rentals, rentals.stages.firstWhere((x) => x.key == 'done'), paid: 8000, box: cash));
  final now1 = keep(
    at(1).sheet(rentals, chairs, 'Répétition de la chorale', {
      'contact': parish,
      'start': ago(1),
      'end': ago(0),
      'deposit': 5000,
      ...lines(40, 4000),
    }),
  ).last;
  keep(at(1).stage(now1, rentals, rentals.stages.firstWhere((x) => x.key == 'out')));
  keep(at(0).sheet(types['task']!, sewing, 'Acheter du fil bordeaux', {'due': ago(0)}));
  keep(
    at(0).sheet(types['delivery']!, juice, '10 bissap pour la réunion', {
      'contact': yawa,
      'due': ago(-1),
      'address': 'Près de l’école',
      'amount': 5000,
    }),
  );

  // A phone writes the time of each gesture; here the day gives it.
  var i = 0;
  stdout.write(
    jsonEncode([
      for (final r in recs.values)
        (r.kind == Kind.move
                ? r.put({'at': DateTime.parse(r.data['day'] as String).millisecondsSinceEpoch + 28800000 + 1000 * i++})
                : r)
            .toJson(),
    ]),
  );
}
