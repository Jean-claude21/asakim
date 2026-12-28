import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'phone.dart';

void main() {
  testWidgets('Afi: from the first opening to the first sale, without account or network', (tester) async {
    final p = Phone(tester);
    await p.open();
    await p.shot('01-first');
    await p.say('Je fais du jus et je couds des robes');
    await p.shot('02-chosen');
    await p.tap('Continuer avec 2');
    await p.shot('03-prepare');
    await p.write('Nom de l’article', 'Bissap');
    await p.write('Prix de vente', '500');
    await p.write('Ce qu’un seul te coûte', '200');
    await p.shot('04-item');
    await p.tap('Ensuite');
    await p.shot('05-second');
    await p.tap('Continuer');
    await p.write('Ton prénom', 'Afi');
    await p.write('Argent : Espèces', '10000');
    await p.shot('06-start');
    await p.tap('Ouvrir mon carnet');
    await p.shot('07-home-empty');
    expect(p.ledger.mine, hasLength(2));
    expect(p.ledger.mine.first.trade, 'drinks', reason: 'what she said first comes first');
    expect(p.ledger.books.cash, 10000);

    await p.say('J’ai vendu 3 bissap à Yawa, elle paie demain');
    await p.shot('08-understood');
    await p.tap('Noter 1');
    await p.shot('09-home-one');
    expect(p.ledger.books.moves, hasLength(1));
    expect(Move(p.ledger.books.moves.single).amount, 1500);
    expect(p.ledger.books.cash, 10000, reason: 'sold on credit');
    p.sees('Yawa');

    await p.tap('Noter', last: true);
    await p.shot('10-log');
    await p.tap('J’ai pris pour moi');
    await p.shot('11-draw');
    await p.write('Combien ?', '2000');
    await p.tap('Noter 2');
    expect(p.ledger.books.cash, 8000);

    await p.tap('Dettes');
    await p.shot('12-debts');
    await p.tap('Yawa');
    await p.shot('13-contact');
    await p.tap('On m’a payé');
    await p.shot('14-receive');
    await p.tap('Noter 1');
    expect(p.ledger.books.cash, 9500);

    // Closing and opening again.
    await p.open();
    expect(p.ledger.books.cash, 9500);
    p.sees('Bonjour Afi');
  });

  testWidgets('Afi: a mistake is taken back, a gesture is corrected', (tester) async {
    final p = Phone(tester);
    await p.open();
    await p.say('je vends des chaussures');
    await p.tap('Continuer avec 1');
    await p.write('Nom de l’article', 'Sandale');
    await p.write('Prix de vente', '4000');
    await p.tap('Continuer');
    await p.tap('Ouvrir mon carnet');
    await p.say('vendu 2 sandale');
    await p.tap('Noter 8');
    expect(p.ledger.books.cash, 8000);
    await p.tap('Annuler');
    expect(p.ledger.books.moves, isEmpty);
    await p.say('vendu 2 sandale');
    await p.tap('Noter 8');
    await p.tap('Journal');
    await p.shot('20-journal');
    await p.tap('Sandale');
    await p.shot('21-move');
    await p.tap('Corriger');
    await p.write('Montant total', '7000');
    await p.tap('Enregistrer 7');
    expect(p.ledger.books.cash, 7000);
    expect(p.ledger.books.moves, hasLength(1));
  });
}
