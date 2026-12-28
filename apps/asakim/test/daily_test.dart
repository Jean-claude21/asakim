import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'phone.dart';

/// Ordinary days: several things at once, what is missing, what is offered, what is attached.
void main() {
  Future<Phone> shop(WidgetTester t) async {
    final p = Phone(t);
    await p.open();
    await p.say('Je fais du jus');
    await p.tap('Continuer avec 1');
    await p.write('Nom de l’article', 'Bissap');
    await p.write('Prix de vente', '500');
    await p.write('Ce qu’un seul te coûte', '200');
    await p.tap('Continuer');
    await p.write('Argent : Espèces', '1000');
    await p.tap('Ouvrir mon carnet');
    return p;
  }

  testWidgets('one sentence, two gestures, two forms, and warnings that never block', (tester) async {
    final p = await shop(tester);
    await p.say('j’ai acheté du sucre à 5000 et vendu 4 bissap');
    await p.shot('a0-first-of-two');
    p.sees('5');
    await p.tap('Noter 5');
    await p.shot('a1-second-of-two');
    await p.tap('Noter 2');
    expect([for (final r in p.ledger.books.moves) Move(r).amount], [5000, 2000]);
    expect(p.ledger.books.cash, -2000, reason: 'spending more than the box holds is written anyway');

    await p.tap('Noter', last: true);
    await p.tap('J’ai pris pour moi');
    await p.tap('Noter', last: true);
    await p.shot('a2-missing');
    expect(p.ledger.books.moves, hasLength(2), reason: 'an empty form writes nothing');
  });

  testWidgets('what was said stays when the business is chosen after', (tester) async {
    final p = Phone(tester);
    await p.open();
    await p.say('Je fais du jus et je couds des robes');
    await p.tap('Continuer avec 2');
    await p.tap('Ensuite');
    await p.tap('Continuer');
    await p.tap('Ouvrir mon carnet');
    await p.say('J’ai vendu 3 gâteaux à Yawa pour 1500');
    await p.shot('a6-heard');
    p.sees('3 Gâteaux · Yawa');
    await p.shot('a6-heard');
    await p.tap('Jus');
    await p.shot('a7-heard-kept');
    await p.tap('Noter 1');
    final sale = Move(p.ledger.books.moves.single);
    expect(sale.amount, 1500);
    expect(sale.lines.single.qty, 3);
    expect(p.ledger.notebook.of(Kind.item).map((r) => r.data['name'].toString().toLowerCase()), contains('gâteaux'));
  });

  testWidgets('a reminder opens WhatsApp, nothing leaves alone', (tester) async {
    final p = await shop(tester);
    await p.say('J’ai vendu 3 bissap à Yawa, elle paie demain');
    await p.tap('Noter 1');
    final yawa = p.ledger.notebook.of(Kind.contact).single;
    await p.ledger.save([yawa.put({'phone': '+228 90 00 00 00'})]);
    await p.tap('Dettes');
    await p.tap('Yawa');
    await p.shot('a3-contact');
    expect(p.device.done, isEmpty);
    await p.tap('Rappeler');
    expect(p.device.done.single, startsWith('https://wa.me/22890000000?text='));
  });

  testWidgets('a section is offered when it helps, once, and hiding it erases nothing', (tester) async {
    final p = await shop(tester);
    final b = p.ledger.mine.single.rec.id;
    for (final day in [1, 2, 3]) {
      await p.ledger.save([
        ...p.ledger.clerk(b).commit(
          Draft(type: MoveType.expense, business: b, amount: 500, category: 'transport', day: '2026-12-0$day', box: p.ledger.boxes().first.rec.id),
        ),
      ]);
    }
    await p.settle();
    p.sees('Livraisons');
    await p.shot('a4-offer');
    await p.tap('Pas maintenant');
    p.seesNot('Pas maintenant');
    await p.open();
    p.seesNot('Pas maintenant');

    await p.ledger.save([p.ledger.mine.single.withModule('deliveries', on: true)]);
    final type = p.ledger.setup(b).type('delivery')!;
    await p.ledger.save(p.ledger.clerk(b).sheet(type, b, 'Dix jus', {'due': '2026-12-14'}));
    await p.settle();
    p.sees('Dix jus');
    await p.ledger.save([p.ledger.mine.single.withModule('deliveries', on: false)]);
    await p.tap('Jus');
    p.seesNot('Dix jus');
    await p.ledger.save([p.ledger.mine.single.withModule('deliveries', on: true)]);
    await p.settle();
    p.sees('Dix jus');

    await p.tap('Dix jus');
    await p.tap('Ajouter une note');
    await p.write('Note', 'Sonner deux fois');
    await p.tap('Enregistrer');
    await p.scrollTo('Sonner deux fois');
    p.sees('Sonner deux fois');
    await p.tap('Ajouter une photo');
    await p.tap('Choisir');
    await p.shot('a5-notes');
    expect(find.byWidgetPredicate((w) => w is Image && w.semanticLabel == 'Photo'), findsWidgets);
  });
}
