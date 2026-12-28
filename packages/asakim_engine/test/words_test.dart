import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixture.dart';

void main() {
  final c = loadCatalog();
  Rec r(String kind, String id, Map<String, dynamic> d, [String? b]) => Rec(id: id, kind: kind, space: 's', business: b, data: d);
  final h = Hearing(
    catalog: c,
    currency: c.currency('XOF'),
    today: '2026-12-28',
    businesses: [
      Business(r('business', 'jus', {'name': 'Jus', 'modules': ['making', 'stock']})),
      Business(r('business', 'sew', {'name': 'Couture', 'modules': ['orders']})),
    ],
    items: [
      Item(r('item', 'bissap', {'name': 'Jus de bissap', 'price': 500}, 'jus')),
      Item(r('item', 'ging', {'name': 'Jus de gingembre', 'price': 600}, 'jus')),
    ],
    contacts: [Contact(r('contact', 'yawa', {'name': 'Yawa'})), Contact(r('contact', 'dede', {'name': 'Dédé', 'supplier': true}))],
    boxes: [CashBox(r('box', 'cash', {'name': 'Espèces', 'icon': 'cash'})), CashBox(r('box', 'momo', {'name': 'Mobile Money', 'icon': 'mobile'}))],
    iOwe: {'dede'},
  );
  Draft one(String s) => listen(s, h).single;

  test('a sale on credit', () {
    final d = one("J'ai vendu 3 bissap à Yawa, elle paie demain");
    expect((d.type, d.business, d.lines.single.item, d.lines.single.qty, d.amount), (MoveType.sell, 'jus', 'bissap', 3, 1500));
    expect((d.credit, d.contact, d.due), (true, 'yawa', '2026-12-29'));
  });
  test('two gestures in one sentence', () {
    final d = listen("J'ai acheté du sucre à 5 000 et vendu 4 gingembre", h);
    expect(d.map((x) => x.type), [MoveType.buy, MoveType.sell]);
    expect((d[0].label, d[0].amount, d[0].use), ('Sucre', 5000, 'supply'));
    expect((d[1].lines.single.item, d[1].amount), ('ging', 2400));
  });
  test('an order with its advance and its day', () {
    final d = one('Adjo veut une robe à 15 000, elle a donné 8 000, pour samedi');
    expect((d.order, d.business, d.newContact, d.label), (true, 'sew', 'Adjo', 'Robe'));
    expect((d.amount, d.paidNow, d.due), (15000, 8000, '2027-01-02'));
  });
  test('being paid, paying a supplier, spending, taking', () {
    var d = one("Yawa m'a payé 1500 par momo");
    expect((d.type, d.contact, d.amount, d.box), (MoveType.collect, 'yawa', 1500, 'momo'));
    d = one("J'ai payé Dédé 8000");
    expect((d.type, d.contact, d.amount), (MoveType.pay, 'dede', 8000));
    d = one("J'ai payé 2000 de transport");
    expect((d.type, d.category, d.amount), (MoveType.expense, 'transport', 2000));
    d = one("J'ai pris 10 mille pour l'école");
    expect((d.type, d.category, d.amount), (MoveType.draw, 'school', 10000));
  });
  test('unit price, whole price, number words', () {
    expect(one("J'ai vendu deux bissap à 450").amount, 900);
    expect(one("J'ai vendu 10 bissap à 4000").amount, 4000);
    expect(one("J'ai vendu 10 bissap à 400 chacun").amount, 4000);
  });
  test('English works too', () {
    final d = one('I sold 2 gingembre to Kofi on credit');
    expect((d.type, d.newContact, d.credit, d.amount), (MoveType.sell, 'Kofi', true, 1200));
    expect(one('I spent 3000 on rent').category, 'rent');
  });
  test('an unknown item is proposed, nonsense is refused', () {
    final d = one("J'ai vendu 2 savons à 1 000");
    expect((d.newItem, d.newQty, d.amount), ('Savons', 2, 1000));
    expect(listen('Il fait beau', h), isEmpty);
  });

  test('questions are read here, answered by the books', () {
    Query q(String s) => question(s, h)!;
    expect((q('Combien m’a rapporté le jus ce mois ?').metric, q('Combien m’a rapporté le jus ce mois ?').business), (Metric.gain, 'jus'));
    expect(q('Qui me doit de l’argent ?').metric, Metric.owedToMe);
    expect((q('Combien de bissap il me reste ?').metric, q('Combien de bissap il me reste ?').item), (Metric.stock, 'bissap'));
    expect(q('Combien j’ai dépensé la semaine dernière ?').period!.to, '2026-12-27');
    expect(q('How much did I sell today?').period?.from ?? '', '2026-12-28');
    expect(question('J’ai vendu 3 bissap', h), isNull);
  });

  test('the AI can only point to what exists', () {
    final d = Draft.fromJson({
      'type': 'sell', 'business': 'jus', 'contact': 'ghost', 'amount': 1500.4, //
      'lines': [{'item': 'bissap', 'qty': 3, 'amount': 1500}, {'item': 'ghost', 'qty': 1}],
    }, knows: (k, id) => {'jus', 'bissap'}.contains(id))!;
    expect((d.contact, d.lines.length, d.amount), (null, 1, 1500));
    expect(Draft.fromJson({'type': 'delete'}, knows: (_, _) => true), isNull);
  });

  group('catalog', () {
    test('every text exists in both languages', () {
      void walk(Object? v, String at) {
        if (v is Map) {
          if (v.containsKey('fr') || v.containsKey('en')) {
            expect(v['fr'], isNotEmpty, reason: at);
            expect(v['en'], isNotEmpty, reason: at);
          } else {
            v.forEach((k, x) => walk(x, '$at/$k'));
          }
        } else if (v is List) {
          for (final x in v) {
            walk(x, at);
          }
        }
      }

      walk(c.json, '');
    });
    test('trades only use known modules, and open five sections at most', () {
      final known = c.modules.map((m) => m.key).toSet();
      expect(c.trades.length, greaterThanOrEqualTo(12));
      for (final t in c.trades) {
        expect(known.containsAll(t.modules), isTrue, reason: t.key);
        expect(t.modules.length, lessThanOrEqualTo(3), reason: t.key);
        final b = Business(r('business', 'x', {'modules': t.modules, 'own': t.own}));
        for (final s in Setup(c, b).sheets) {
          expect(s.stages.where((x) => x.end == 'done').length, s.key == 'place' ? 0 : 1);
          expect(s.fields.where((f) => !f.more).length, lessThanOrEqualTo(5), reason: '${t.key}/${s.key}');
        }
      }
    });
    test('a sentence finds the trades and the modules', () {
      final d = c.describe('Je fais du jus et je couds des robes, ma sœur m’aide et je livre parfois');
      expect(d.trades.map((t) => t.key), ['drinks', 'sewing']);
      expect(d.modules, containsAll(['deliveries', 'members']));
      expect(c.describe('Je vends des étoiles').trades, isEmpty);
    });
  });

  test('adapting: fields, hidden fields, own sections', () {
    var b = Business(r('business', 'x', {'modules': ['orders']}));
    b = Business(b.withField('order', {'key': 'f1', 'type': 'number', 'label': 'Tour de cou'}));
    b = Business(b.withHidden('order', 'due', hidden: true));
    b = Business(b.withName('order', label: 'Couture', plural: 'Coutures'));
    var t = Setup(c, b).type('orders')!;
    expect(t.field('f1')!.own, isTrue);
    expect(t.field('due'), isNull);
    expect(tr(t.plural, 'fr'), 'Coutures');
    expect(t.bills, isTrue);
    b = Business(b.withHidden('order', 'due', hidden: false));
    expect(Setup(c, b).type('orders')!.field('due'), isNotNull);
    b = Business(b.withSection(name: 'Ruches', bills: true));
    t = Setup(c, b).sheets.last;
    expect((tr(t.label, 'fr'), t.own, t.bills, t.stages.length), ('Ruches', true, true, 2));
  });

  test('money', () {
    final f = c.currency('XOF');
    final e = c.currency('EUR');
    expect(f.format(-12500), '−12\u202f500\u00a0F');
    expect(e.format(1250), '12,50\u00a0€');
    expect((f.parse('12 500 F'), e.parse('12,5'), e.parse('3'), f.parse('')), (12500, 1250, 300, 0));
    expect((f.niceUp(431), f.niceUp(1210)), (450, 1300));
    expect((formatQty(3), formatQty(1.5)), ('3', '1,5'));
  });
  test('days', () {
    expect(addDays('2026-12-31', 1), '2027-01-01');
    expect(Period.month('2026-12-28').before.from, '2026-11-01');
    expect(Period.week('2026-12-28').from, '2026-12-28');
    expect(Period.week('2026-12-28').before.to, '2026-12-27');
  });
}
