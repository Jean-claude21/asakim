import 'dart:convert';

import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late MemoryStorage disk;
  late Notebook n;
  setUp(() {
    disk = MemoryStorage();
    n = Notebook(disk);
  });
  Rec box(int opening) => Rec(id: 'cash', kind: Kind.box, space: n.space, data: {'opening': opening});

  test('closing and opening keeps everything', () async {
    await n.save([box(500)]);
    final again = Notebook(disk);
    expect(again.space, n.space);
    expect(again.books().box('cash'), 500);
    expect(again.pending, {'cash'});
  });

  test('a damaged record does not empty the ledger', () async {
    await n.save([box(500)]);
    disk.records['bad'] = '{"id": 4';
    final again = Notebook(disk);
    expect(again.books().box('cash'), 500);
    expect(again.damaged, ['bad']);
    expect(disk.records, contains('bad'));
  });

  test('every change can be taken back', () async {
    await n.save([box(500)]);
    final u = await n.save([box(900), Rec(id: 'x', kind: Kind.item, space: n.space)]);
    expect(n.books().box('cash'), 900);
    await n.undo(u);
    expect(n.books().box('cash'), 500);
    expect(n.find('x'), isNull);
    final d = await n.delete([n.find('cash')!]);
    expect(n.find('cash'), isNull);
    await n.undo(d);
    expect(n.find('cash'), isNotNull);
  });

  test('a backup opened elsewhere gives the same ledger', () async {
    await n.save([box(500)]);
    await n.setSettings({'currency': 'GHS'});
    final other = Notebook(MemoryStorage());
    expect(await other.restore(n.backup()), 2);
    expect(other.books().box('cash'), 500);
    expect(other.settings['currency'], 'GHS');
    expect(() => other.restore('{"a":1}'), throwsFormatException);
  });

  test('a change made here is not lost under an older one from the server', () async {
    final old = box(100).copy(updatedAt: DateTime.utc(2026));
    await n.save([box(500)]);
    await n.receive([old]);
    expect(n.books().box('cash'), 500);
    await n.receive([box(700).copy(updatedAt: DateTime.now().toUtc().add(const Duration(minutes: 1)))]);
    expect(n.books().box('cash'), 700);
    expect(n.pending, isEmpty);
  });

  test('signing in brings the ledger along, sync empties the waiting list', () async {
    await n.save([box(500)]);
    final sent = <Object?>[];
    final api = Api('http://x', client: MockClient((q) async {
      final b = jsonDecode(q.body) as Map;
      if (q.url.path.endsWith('sign-in')) return http.Response(jsonEncode({'token': 't', 'email': 'a@b.c', 'space': 'home'}), 200);
      sent.addAll(b['changes'] as List);
      return http.Response(jsonEncode({'changes': <Object>[], 'cursors': {'home': 3}, 'shared': <Object>[], 'more': false}), 200);
    }));
    final a = Account(api, n, MemorySafe());
    final s = Sync(n, a);
    expect(s.state, SyncState.off);
    await a.signIn(email: 'a@b.c', password: 'x');
    expect(n.space, 'home');
    await s.run();
    expect((sent.single! as Map)['space'], 'home');
    expect(s.state, SyncState.saved);
    s.dispose();
  });

  test('without network nothing is lost', () async {
    await n.save([box(500)]);
    final a = Account(Api('http://x', client: MockClient((_) => throw Exception('down')), token: 't'), n, MemorySafe());
    final s = Sync(n, a);
    await s.run();
    expect(s.state, SyncState.offline);
    expect(n.pending, {'cash'});
    s.dispose();
  });

  test('a closed shared ledger leaves the phone', () async {
    await n.setShared([const SharedSpace(id: 'o', role: 'seller', owner: 'Afi')]);
    await n.receive([Rec(id: 'b', kind: Kind.business, space: 'o')]);
    expect(n.find('b'), isNotNull);
    await n.setShared([]);
    expect(n.find('b'), isNull);
  });
}
