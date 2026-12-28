import 'dart:async';
import 'dart:convert';

import 'package:asakim_data/src/account.dart';
import 'package:asakim_data/src/api.dart';
import 'package:asakim_data/src/notebook.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter/foundation.dart';

enum SyncState { off, saved, waiting, busy, offline }

/// Sends what was written here and takes what was written elsewhere.
///
/// It runs when the app opens, when it comes back, and shortly after a change. Never on a timer.
class Sync extends ChangeNotifier {
  Sync(this.notebook, this.account) {
    notebook.addListener(_changed);
    account.addListener(notifyListeners);
  }

  final Notebook notebook;
  final Account account;
  Timer? _soon;
  Future<void>? _running;
  bool _offline = false;

  SyncState get state {
    if (!account.signedIn) return SyncState.off;
    if (_running != null) return SyncState.busy;
    if (_offline) return SyncState.offline;
    return notebook.pending.isEmpty ? SyncState.saved : SyncState.waiting;
  }

  void _changed() {
    if (!account.signedIn || notebook.pending.isEmpty || _running != null) return;
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 3), () => unawaited(run()));
  }

  Future<void> run() => _running ??= _run().whenComplete(() {
    _running = null;
    notifyListeners();
  });

  Future<void> _run() async {
    if (!account.signedIn) return;
    notifyListeners();
    try {
      var more = true;
      // A page at a time, sent or received.
      for (var i = 0; more && i < 200; i++) {
        final out = <Rec>[];
        var size = 0;
        for (final id in notebook.pending) {
          final r = notebook.everything.where((r) => r.id == id).firstOrNull;
          if (r == null) continue;
          size += jsonEncode(r.data).length;
          if (out.isNotEmpty && (size > 1500000 || out.length >= 300)) break;
          out.add(r);
        }
        final cursors = (jsonDecode(notebook.storage.meta('cursors') ?? '{}') as Map).cast<String, dynamic>();
        final j = await account.api.post('/v1/sync', {
          'cursors': cursors,
          'changes': [for (final r in out) r.toJson()],
        });
        await notebook.sent(out);
        await notebook.setShared([for (final s in j['shared'] as List) SharedSpace.fromJson((s as Map).cast())]);
        await notebook.receive([for (final r in j['changes'] as List) Rec.fromJson((r as Map).cast())]);
        await notebook.storage.setMeta('cursors', jsonEncode(j['cursors']));
        more = j['more'] == true || (out.isNotEmpty && notebook.pending.isNotEmpty);
      }
      _offline = false;
    } on ApiError catch (e) {
      _offline = e.offline || e.status >= 500;
      if (e.status == 401) await account.safe.write(account.api.token = null);
    }
  }

  @override
  void dispose() {
    _soon?.cancel();
    notebook.removeListener(_changed);
    account.removeListener(notifyListeners);
    super.dispose();
  }
}
