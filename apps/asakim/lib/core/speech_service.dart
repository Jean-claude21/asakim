import 'dart:async';
import 'dart:convert';

import 'package:asakim/core/ledger_service.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';

/// What came out of a sentence.
class Understood {
  const Understood({this.drafts = const [], this.answer, this.text = ''});

  final List<Draft> drafts;
  final Answer? answer;
  final String text;
  bool get empty => drafts.isEmpty && answer == null;
}

/// Reads a sentence, a voice or a receipt. The phone tries first; the AI helps when it is there.
class SpeechService {
  SpeechService(this.ledger, this.api, this.account);

  final LedgerService ledger;
  final Api api;
  final Account account;

  /// Voice and pictures need the server.
  bool get smart => account.signedIn;

  bool _knows(String kind, String id) {
    final r = ledger.notebook.find(id);
    return r != null && r.kind == kind;
  }

  Future<Understood> read(String sentence, {String? business}) async {
    final h = ledger.hearing(current: business);
    final q = question(sentence, h);
    if (q != null) return Understood(answer: _answer(q), text: sentence);
    final here = listen(sentence, h);
    if (here.isNotEmpty && here.every(_complete)) return Understood(drafts: here, text: sentence);
    if (smart) {
      try {
        final u = _fromServer(
          await api.post('/v1/ai/read', {'text': sentence, 'context': _context(business)}),
          sentence,
        );
        if (!u.empty) return u;
      } on ApiError {
        // The path without AI takes over.
      }
    }
    return Understood(drafts: here, text: sentence);
  }

  bool _complete(Draft d) =>
      d.business != null && (d.type == MoveType.make || d.amount > 0) && (d.lines.isNotEmpty || d.newItem == null);

  /// Throws an [ApiError] when the server cannot be reached.
  Future<String> transcribe(List<int> audio, String mime) async {
    final names = {
      for (final c in ledger.contacts().take(30)) c.name,
      for (final b in ledger.all) ...ledger.items(b.rec.id).take(10).map((i) => i.name),
    };
    final j = await api.post('/v1/ai/hear', {
      'audio': base64Encode(audio),
      'mime': mime,
      'lang': ledger.lang,
      'names': names.join(', '),
    }, const Duration(seconds: 60));
    return (j['text'] as String? ?? '').trim();
  }

  Future<Understood> see(String picture, {String? business}) async => _fromServer(
    await api.post('/v1/ai/receipt', {'picture': picture, 'context': _context(business)}, const Duration(seconds: 60)),
    '',
  );

  /// The activities a person describes: from the words, or from the AI when words are not enough.
  Future<({List<String> trades, Set<String> modules, Map<String, String> names})> describe(String sentence) async {
    final d = ledger.catalog.describe(sentence);
    if (d.trades.isEmpty && smart) {
      try {
        final j = await api.post('/v1/ai/describe', {'text': sentence, 'lang': ledger.lang});
        final known = ledger.catalog.trades.map((t) => t.key).toSet();
        final list = jsonList(j['businesses']).where((b) => known.contains(b['trade'])).toList();
        return (
          trades: [for (final b in list) b['trade'] as String],
          modules: {
            for (final b in list)
              for (final m in (b['modules'] as List?) ?? const [])
                if (ledger.catalog.module(m as String) != null) m,
          },
          names: {for (final b in list) b['trade'] as String: b['name'] as String? ?? ''},
        );
      } on ApiError {
        // The list of trades is on screen anyway.
      }
    }
    return (trades: [for (final t in d.trades) t.key], modules: d.modules, names: const <String, String>{});
  }

  Answer _answer(Query q) =>
      Answer.from(q, ledger.booksOf(q.business), ledger.today, businesses: ledger.mine.map((b) => b.rec.id));

  Understood _fromServer(Map<String, dynamic> j, String text) {
    final q = j['question'];
    if (q is Map) {
      final query = Query.fromJson(q.cast(), ledger.today, knows: _knows);
      if (query != null) return Understood(answer: _answer(query), text: text);
    }
    final unit = ledger.currency.unit;
    return Understood(
      text: text,
      drafts: [
        for (final d in jsonList(j['gestures']))
          ?Draft.fromJson({
            ...d,
            // The model speaks in whole money; the ledger counts in the smallest unit.
            for (final k in ['amount', 'paid', 'cost'])
              if (d[k] is num) k: (d[k] as num) * unit,
            'lines': [
              for (final l in jsonList(d['lines'])) {...l, 'amount': (l['amount'] as num? ?? 0) * unit},
            ],
          }, knows: _knows),
      ],
    );
  }

  /// Names only: never a balance, a phone number or a past gesture.
  Map<String, dynamic> _context(String? business) => {
    'today': ledger.today,
    'lang': ledger.lang,
    'currency': ledger.currency.code,
    'current': ?business,
    'businesses': [
      for (final b in ledger.all) {'id': b.rec.id, 'name': b.name, 'modules': b.modules},
    ],
    'items': [
      for (final b in ledger.all)
        for (final i in ledger.items(b.rec.id).take(80))
          {'id': i.rec.id, 'business': b.rec.id, 'name': i.name, 'price': i.price / ledger.currency.unit},
    ],
    'contacts': [
      for (final c in ledger.contacts().take(200)) {'id': c.rec.id, 'name': c.name},
    ],
    'boxes': [
      for (final b in ledger.boxes(business)) {'id': b.rec.id, 'name': b.name},
    ],
    'expenses': [for (final c in ledger.catalog.expenses) c.key],
    'draws': [for (final c in ledger.catalog.draws) c.key],
  };
}
