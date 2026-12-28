import 'dart:convert';

import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// A four-figure code that keeps a borrowed phone from showing the numbers.
class LockService extends ChangeNotifier {
  LockService(this.storage) : _closed = storage.meta('lock') != null;

  final Storage storage;
  bool _closed;
  int _wrong = 0;
  DateTime? _until;
  DateTime? _left;

  bool get on => storage.meta('lock') != null;
  bool get closed => on && _closed;

  /// How long to wait after too many wrong codes.
  Duration wait(DateTime now) => _until == null || now.isAfter(_until!) ? Duration.zero : _until!.difference(now);

  String _hash(String salt, String code) {
    var h = utf8.encode('$salt:$code');
    for (var i = 0; i < 20000; i++) {
      h = Uint8List.fromList(sha256.convert(h).bytes);
    }
    return base64Encode(h);
  }

  Future<void> set(String? code) async {
    if (code == null) {
      await storage.setMeta('lock', null);
    } else {
      final salt = newId();
      await storage.setMeta('lock', '$salt:${_hash(salt, code)}');
    }
    _closed = false;
    notifyListeners();
  }

  bool open(String code, DateTime now) {
    if (wait(now) > Duration.zero) return false;
    final p = storage.meta('lock')!.split(':');
    if (_hash(p[0], code) != p[1]) {
      if (++_wrong >= 5) {
        _until = now.add(Duration(seconds: 30 * (_wrong - 4)));
      }
      return false;
    }
    _wrong = 0;
    _closed = false;
    notifyListeners();
    return true;
  }

  void left(DateTime now) => _left = now;

  /// A short look at another app does not ask for the code again.
  void back(DateTime now) {
    if (!on || _closed || _left == null || now.difference(_left!) < const Duration(minutes: 1)) return;
    _closed = true;
    notifyListeners();
  }
}
