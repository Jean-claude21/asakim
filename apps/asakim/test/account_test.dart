import 'dart:convert';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'phone.dart';

Map<String, dynamic> rec(String id, String kind, Map<String, dynamic> data, {String? business, String space = 'afi'}) => {
  'id': id, 'kind': kind, 'space': space, 'business': business, 'data': data, 'updatedAt': '2026-12-13T08:00:00.000Z', //
};

/// A server that answers like the real one, for one seller invited by Afi.
http.Client serverFor({required List<Map<String, dynamic>> gives, List<Map<String, dynamic>>? shared, List<Object?>? got}) => MockClient((q) async {
  final body = q.body.isEmpty ? <String, dynamic>{} : (jsonDecode(q.body) as Map).cast<String, dynamic>();
  http.Response ok(Object j) => http.Response.bytes(utf8.encode(jsonEncode(j)), 200);
  switch (q.url.path) {
    case '/v1/account/sign-in' || '/v1/account/sign-up':
      if (body['password'] == 'wrong-one') return http.Response('{"error":"bad_login"}', 401);
      return ok({'token': 't', 'email': body['email'], 'admin': false, 'space': 'mine'});
    case '/v1/sync':
      got?.addAll(body['changes'] as List);
      final first = (body['cursors'] as Map).isEmpty;
      return ok({'changes': first ? gives : <Object>[], 'cursors': {'mine': 'own.1', 'afi': 'k.9'}, 'more': false, 'shared': shared ?? <Object>[]});
  }
  return ok(<String, Object>{});
});

void main() {
  testWidgets('Esi: she sells for Afi and never sees a cost', (tester) async {
    final got = <Object?>[];
    final p = Phone(tester);
    await p.open(
      client: serverFor(
        got: got,
        shared: [{'id': 'afi', 'role': 'seller', 'owner': 'Afi'}],
        gives: [
          rec('me', 'settings', {'name': 'Esi', 'currency': 'XOF'}, space: 'mine'),
          rec('b', 'business', {'name': 'Jus', 'icon': 'drink', 'trade': 'juice', 'modules': ['stock', 'making']}),
          rec('i', 'item', {'name': 'Bissap', 'price': 500, 'nature': 'product'}, business: 'b'),
          rec('box', 'box', {'name': 'Espèces', 'icon': 'cash', 'order': 0}),
        ],
      ),
    );
    await p.tap('J’ai déjà un compte');
    await p.shot('80-sign-in');
    await p.write('Adresse e-mail', 'esi@example.com');
    await p.write('Mot de passe', 'wrong-one');
    await p.tap('Me connecter', last: true);
    await p.shot('81-wrong');
    await p.write('Mot de passe', 'a good one');
    await p.tap('Me connecter', last: true);
    await p.settle();
    await p.shot('82-seller-home');
    p.seesNot('Ton argent');
    p.seesNot('Bilan');
    await p.tap('Bissap');
    await p.shot('83-seller-sale');
    await p.tap('Noter 5');
    await p.tap('Noter');
    await p.shot('84-seller-gestures');
    p.seesNot('J’ai dépensé');
    await p.back();
    await p.tap('Jus');
    await p.shot('85-seller-business');
    p.seesNot('coûté');
    await tester.pump(const Duration(seconds: 4));
    await p.settle();
    final sold = got.cast<Map<String, dynamic>>().where((r) => r['kind'] == 'move').toList();
    expect(sold, hasLength(1));
    expect(sold.single['space'], 'afi');
  });

  testWidgets('A new account asks for what it must', (tester) async {
    final p = Phone(tester);
    await p.open(client: serverFor(gives: []));
    await p.say('je vends du jus');
    await p.tap('Continuer avec 1');
    await p.tap('Continuer');
    await p.tap('Ouvrir mon carnet');
    await p.tap('Moi');
    await p.tap('Créer mon compte');
    await p.shot('86-sign-up');
    await p.tap('Créer mon compte', last: true);
    await p.shot('87-sign-up-missing');
    await p.write('Ton prénom', 'Afi');
    await p.write('Adresse e-mail', 'afi@example.com');
    await p.write('Mot de passe', 'a good one');
    await p.write('Le même', 'another one');
    await p.tap('J’accepte');
    await p.tap('Créer mon compte', last: true);
    p.sees('différents');
    await p.write('Le même', 'a good one');
    await p.tap('Créer mon compte', last: true);
    await p.settle();
    expect(locator<Account>().signedIn, isTrue);
    p.sees('Bonjour Afi');
    expect(p.ledger.mine, hasLength(1), reason: 'what was written before the account is kept');
    // Lets the last saving leave.
    await tester.pump(const Duration(seconds: 4));
    await p.settle();
  });

  testWidgets('Lock code, cash boxes, backup and team without an account', (tester) async {
    final p = Phone(tester);
    await p.open();
    await p.say('je vends du jus');
    await p.tap('Continuer avec 1');
    await p.tap('Continuer');
    await p.tap('Ouvrir mon carnet');
    await p.tap('Moi');
    await p.tap('Ton argent');
    await p.shot('88-boxes');
    await p.back();
    await p.tap('Équipe');
    await p.shot('89-team');
    await p.back();
    await p.tap('Sauvegarder dans un fichier');
    final file = p.device.done.single;
    final fresh = Notebook(MemoryStorage());
    await fresh.restore(file);
    expect(fresh.everything.where((r) => r.kind == Kind.business), hasLength(1));
    await p.scrollTo('Code de verrouillage');
    await p.tap('Code de verrouillage');
    await p.shot('90-lock');
    for (var i = 0; i < 2; i++) {
      await tester.enterText(find.byType(EditableText).hitTestable().first, '2468');
      await p.settle();
    }
    await p.open();
    await p.shot('91-locked');
    expect(find.byIcon(Icons.home), findsNothing);
    await tester.enterText(find.byType(EditableText).hitTestable().first, '1111');
    await p.settle();
    p.sees('Ton code');
    await tester.enterText(find.byType(EditableText).hitTestable().first, '2468');
    await p.settle();
    p.sees('Bonjour');
  });
}
