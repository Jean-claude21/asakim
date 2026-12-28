import 'dart:async';
import 'dart:convert';

import 'package:asakim_data/src/storage.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter/foundation.dart';

/// What a set of changes replaced, to take them back.
class Undo {
  Undo(this.before, this.created);
  final List<Rec> before;
  final List<Rec> created;
}

/// Someone else's ledger opened to this person, with a role.
class SharedSpace {
  const SharedSpace({required this.id, required this.role, required this.owner});

  factory SharedSpace.fromJson(Map<String, dynamic> j) =>
      SharedSpace(id: j['id'] as String, role: j['role'] as String, owner: j['owner'] as String? ?? '');

  final String id;

  /// `partner` sees everything of the business, `seller` only sells.
  final String role;
  final String owner;
  bool get seller => role == 'seller';

  Map<String, dynamic> toJson() => {'id': id, 'role': role, 'owner': owner};
}

/// Every record of this phone. The screens read it, the gestures write it, no network needed.
class Notebook extends ChangeNotifier {
  Notebook(this.storage) {
    for (final e in storage.readAll().entries) {
      try {
        final r = Rec.fromJson((jsonDecode(e.value) as Map).cast<String, dynamic>());
        _recs[r.id] = r;
      } on Object {
        // One damaged record never hides the others. It stays on disk, untouched.
        damaged.add(e.key);
      }
    }
    _space = storage.meta('space') ?? newId();
    if (storage.meta('space') == null) unawaited(storage.setMeta('space', _space));
    final p = storage.meta('pending');
    if (p != null) pending.addAll((jsonDecode(p) as List).cast<String>());
    final s = storage.meta('shared');
    if (s != null) {
      _shared = [for (final x in jsonDecode(s) as List) SharedSpace.fromJson((x as Map).cast())];
    }
  }

  final Storage storage;
  final Map<String, Rec> _recs = {};
  final Map<String, Books> _books = {};
  final List<String> damaged = [];

  /// Records the server does not have yet.
  final Set<String> pending = {};
  late String _space;
  List<SharedSpace> _shared = [];

  String get space => _space;
  List<SharedSpace> get shared => _shared;
  SharedSpace? sharedSpace(String? id) => _shared.where((s) => s.id == id).firstOrNull;

  Rec? find(String? id) {
    final r = id == null ? null : _recs[id];
    return r == null || r.deleted ? null : r;
  }

  Iterable<Rec> get everything => _recs.values;

  /// The live records of a kind, in one ledger.
  List<Rec> of(String kind, {String? space, String? business}) => [
    for (final r in _recs.values)
      if (!r.deleted && r.kind == kind && r.space == (space ?? _space) && (business == null || r.business == business)) r,
  ];

  /// The computed numbers of a ledger, kept until something changes in it.
  Books books([String? space]) {
    final s = space ?? _space;
    return _books[s] ??= Books(_recs.values.where((r) => r.space == s));
  }

  Map<String, dynamic> get settings => find('settings-$_space')?.data ?? const {};

  Future<void> setSettings(Map<String, dynamic> changes) => save([settingsWith(changes)]);

  Rec settingsWith(Map<String, dynamic> changes) =>
      (find('settings-$_space') ?? Rec(id: 'settings-$_space', kind: Kind.settings, space: _space)).put(changes);

  /// Writes records. Gives what is needed to take it back.
  Future<Undo> save(List<Rec> recs) async {
    final undo = Undo(
      [for (final r in recs) ?_recs[r.id]],
      [
        for (final r in recs)
          if (_recs[r.id] == null) r,
      ],
    );
    await _write(recs, mine: true);
    return undo;
  }

  Future<Undo> delete(Iterable<Rec> recs) => save([for (final r in recs) r.copy(deleted: true)]);

  Future<void> undo(Undo u) => _write([
    for (final r in u.before) r.copy(),
    for (final r in u.created) r.copy(deleted: true),
  ], mine: true);

  /// Takes in what the server sent. A change made here since then is kept.
  Future<void> receive(List<Rec> recs) => _write([
    for (final r in recs)
      if (!pending.contains(r.id) || _recs[r.id]!.updatedAt.isBefore(r.updatedAt)) r,
  ], mine: false);

  Future<void> _write(List<Rec> recs, {required bool mine}) async {
    if (recs.isEmpty) return;
    for (final r in recs) {
      _recs[r.id] = r;
      _books.remove(r.space);
      mine ? pending.add(r.id) : pending.remove(r.id);
    }
    notifyListeners();
    await storage.write({for (final r in recs) r.id: jsonEncode(r.toJson())});
    await _keepPending();
  }

  Future<void> _keepPending() => storage.setMeta('pending', jsonEncode(pending.toList()));

  Future<void> sent(List<Rec> recs) async {
    for (final r in recs) {
      // Changed again while it was travelling: it leaves again next time.
      if (_recs[r.id]?.updatedAt == r.updatedAt) pending.remove(r.id);
    }
    await _keepPending();
    notifyListeners();
  }

  /// Joins the ledger of an account, bringing along what was written before signing in.
  Future<void> moveTo(String space) async {
    if (space == _space) return;
    final old = _space;
    final mine = _recs.values.where((r) => r.space == old).toList();
    final gone = mine.where((r) => r.kind == Kind.settings).map((r) => r.id).toList();
    _space = space;
    await storage.setMeta('space', space);
    for (final id in gone) {
      _recs.remove(id);
      pending.remove(id);
    }
    await storage.remove(gone);
    _books.clear();
    await _write([
      for (final r in mine)
        if (r.kind != Kind.settings) r.copy(space: space, updatedAt: r.updatedAt),
    ], mine: true);
    notifyListeners();
  }

  /// The ledgers opened to this person now. The records of a closed one leave the phone.
  Future<void> setShared(List<SharedSpace> spaces) async {
    final open = {_space, ...spaces.map((s) => s.id)};
    final gone = _recs.values.where((r) => !open.contains(r.space)).map((r) => r.id).toList();
    for (final id in gone) {
      _recs.remove(id);
      pending.remove(id);
    }
    _shared = spaces;
    _books.clear();
    await storage.remove(gone);
    await storage.setMeta('shared', jsonEncode([for (final s in spaces) s.toJson()]));
    notifyListeners();
  }

  /// Empties the phone and starts a new ledger.
  Future<void> wipe() async {
    final keys = [..._recs.keys, ...damaged];
    _recs.clear();
    _books.clear();
    pending.clear();
    _shared = [];
    _space = newId();
    await storage.remove(keys);
    for (final k in ['pending', 'shared', 'cursors']) {
      await storage.setMeta(k, null);
    }
    await storage.setMeta('space', _space);
    notifyListeners();
  }

  /// The whole ledger in one text, to keep or to open on another phone.
  String backup() => jsonEncode({
    'asakim': 1,
    'savedAt': DateTime.now().toUtc().toIso8601String(),
    'records': [
      for (final r in _recs.values)
        if (r.space == _space && !r.deleted) r.toJson(),
    ],
  });

  /// Opens a backup inside this ledger. Throws a [FormatException] when it is not one.
  Future<int> restore(String text) async {
    final j = jsonDecode(text);
    if (j is! Map || j['asakim'] != 1 || j['records'] is! List) throw const FormatException('not a backup');
    final old = <Rec>[for (final r in j['records'] as List) Rec.fromJson((r as Map).cast())];
    await _write([
      for (final r in old)
        r.kind == Kind.settings
            ? Rec(id: 'settings-$_space', kind: Kind.settings, space: _space, data: r.data)
            : r.copy(space: _space),
    ], mine: true);
    return old.length;
  }
}
