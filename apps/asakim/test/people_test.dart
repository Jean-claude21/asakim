import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import 'phone.dart';

/// The other people of docs/PERSONAS.md, each on the point that makes them say yes.
void main() {
  Future<Phone> start(WidgetTester t, String said, int n, {double text = 1, String lang = 'fr'}) async {
    final p = Phone(t, text: text, lang: lang);
    await p.open();
    await p.say(said);
    await p.tap(lang == 'fr' ? 'Continuer avec $n' : 'Continue with $n');
    return p;
  }

  testWidgets('Mensah: an order with an advance, a rental, nothing gets lost', (tester) async {
    final p = await start(tester, 'menuiserie et location de chaises', 2);
    await p.shot('30-carpenter');
    await p.tap('Ensuite');
    await p.shot('31-rental');
    await p.write('Nom de l’article', 'Chaise');
    await p.write('Prix de vente', '100');
    p.sees('Combien en as-tu');
    await p.scrollTo('Combien en as-tu');
    await p.tap('Continuer');
    await p.tap('Ouvrir mon carnet');
    final wood = p.ledger.mine.firstWhere((b) => b.has('orders'));
    await p.tap(wood.name);
    await p.shot('32-business');
    await p.tap('Ajouter');
    await p.shot('33-order-form');
    await p.write('Quelle commande', 'Porte en teck');
    await p.write('Pour qui', 'Kofi');
    await p.write('Prix convenu', '60000');
    await p.write('Avance reçue', '20000');
    await p.shot('34-order-filled');
    await p.tap('Enregistrer');
    await p.shot('35-order');
    p.sees('40');
    expect(p.ledger.books.cash, 20000, reason: 'the advance is in the cash box');
    expect(p.ledger.books.report().sold, 0, reason: 'an advance is not a gain yet');
    await p.tap('Commencer');
    await p.tap('C’est prêt');
    await p.shot('36-ready');
    await p.tap('Remettre');
    await p.shot('37-hand-over');
    await p.tap('Noter 40');
    expect(p.ledger.books.report().sold, 60000);
    expect(p.ledger.books.cash, 60000);
    await p.shot('38-done');

    // The chairs go out, then come back.
    await p.back();
    await p.back();
    await p.tap('Location de matériel');
    await p.tap('Ajouter');
    await p.shot('39-rental-form');
    await p.tap('Chaise');
    await p.write('Pour quelle occasion', 'Mariage');
    await p.write('À qui', 'Awa');
    await p.icon('Plus');
    await p.write('Prix de la location', '5000');
    await p.shot('39-rental-filled');
    await p.tap('Enregistrer');
    await p.tap('Donner le matériel');
    expect(p.ledger.books.moves.length, greaterThan(0));
    await p.back();
    await p.shot('39-rental-out');
    p.sees('sortis');
  });

  testWidgets('Mariam: a customer in two touches, with very large text', (tester) async {
    final p = await start(tester, 'coiffure', 1, text: 1.6);
    await p.shot('40-large');
    await p.write('Nom de l’article', 'Tresses');
    await p.write('Prix de vente', '3000');
    await p.tap('Continuer');
    await p.tap('Ouvrir mon carnet');
    await p.shot('41-large-home');
    await p.tap('Tresses');
    await p.shot('42-large-sale');
    await p.tap('Noter 3');
    expect(p.ledger.books.report().sold, 3000);
    await p.tap('Moi');
    await p.shot('43-large-me');
  });

  testWidgets('Kossi: the animals and what they cost', (tester) async {
    final p = await start(tester, 'élevage et transport en moto', 2);
    await p.tap('Ensuite');
    await p.tap('Continuer');
    await p.tap('Ouvrir mon carnet');
    await p.say('j’ai payé 4000 d’essence');
    await p.shot('50-expense');
    await p.tap('Transport');
    await p.tap('Noter 4');
    expect(p.ledger.books.report().spent, 4000);
    await p.tap('Bilan');
    await p.shot('51-report');
    p.sees('Tu perds');
  });

  testWidgets('Sena: her own field, her own stage and a section of her own', (tester) async {
    final p = await start(tester, 'traiteur', 1);
    await p.tap('Continuer');
    await p.tap('Ouvrir mon carnet');
    final b = p.ledger.mine.single;
    await p.tap('Moi');
    await p.shot('60-me');
    await p.icon('Adapter ${b.name}');
    await p.shot('61-adapt');
    await p.shot('62-list');
    await p.scrollTo('Champs et étapes');
    await p.shot('62-fields');
    await p.tap('Commandes', last: true);
    await p.tap('Ajouter un champ');
    await p.shot('63-field');
    await p.write('Nom du champ', 'Nombre de convives');
    await p.tap('Nombre', last: true);
    await p.tap('Enregistrer');
    expect(p.ledger.setup(b.rec.id).type('order')!.fields.map((f) => p.ledger.text(f.label)), contains('Nombre de convives'));
    await p.shot('64-field-added');
    await p.scrollTo('Étapes');
    await p.tap('Ajouter', last: true);
    await p.write('Nom de l’étape', 'Goûter');
    await p.tap('Enregistrer');
    expect(p.ledger.setup(b.rec.id).type('order')!.stages.map((s) => p.ledger.text(s.label)), contains('Goûter'));
    await p.back();
    await p.tap('Nouvelle section');
    await p.shot('65-section');
    await p.write('Nom de la section', 'Formations');
    await p.tap('Créer la section');
    await p.back();
    await p.shot('66-after');
    await p.back();
    await p.tap('Accueil');
    await p.tap(b.name);
    p.sees('Formations');
    await p.shot('67-own-section');
  });

  testWidgets('Everything in English too', (tester) async {
    final p = await start(tester, 'I sell juice', 1, lang: 'en');
    await p.write('Name of the item', 'Hibiscus');
    await p.write('Selling price', '500');
    await p.tap('Continue');
    await p.tap('Open my ledger');
    await p.say('I sold 2 hibiscus');
    await p.tap('Write 1');
    expect(Move(p.ledger.books.moves.single).amount, 1000);
    await p.shot('70-english');
    await p.say('how much did I earn');
    await p.shot('71-answer');
    p.sees('You earned');
    for (final (code, sign) in [('NGN', '₦'), ('GHS', '₵')]) {
      await p.ledger.setCurrency(p.ledger.catalog.currency(code));
      await p.settle();
      p.sees('500\u00a0${code == 'GHS' ? 'GH' : ''}$sign');
      await p.shot('72-$code');
    }
  });
}
