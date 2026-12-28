import 'package:asakim_data/src/api.dart';
import 'package:asakim_data/src/notebook.dart';
import 'package:flutter/foundation.dart';

/// Where the session token is kept: the safe of the phone.
abstract interface class TokenSafe {
  Future<String?> read();
  Future<void> write(String? token);
}

class MemorySafe implements TokenSafe {
  String? token;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String? t) async => token = t;
}

/// The person's account. Asakim works without one.
class Account extends ChangeNotifier {
  Account(this.api, this.notebook, this.safe);

  final Api api;
  final Notebook notebook;
  final TokenSafe safe;

  String? get email => notebook.storage.meta('email');
  bool get admin => notebook.storage.meta('admin') == '1';
  bool get signedIn => api.token != null;

  Future<void> open() async {
    api.token = await safe.read();
    notifyListeners();
  }

  Future<void> signUp({required String name, required String email, required String password, required String lang}) async =>
      await _enter(await api.post('/v1/account/sign-up', {
        'name': name,
        'email': email,
        'password': password,
        'acceptTerms': true,
        'lang': lang,
        'space': notebook.space,
      }));

  Future<void> signIn({required String email, required String password}) async =>
      await _enter(await api.post('/v1/account/sign-in', {'email': email, 'password': password, 'space': notebook.space}));

  Future<void> forgot(String email, String lang) => api.post('/v1/account/forgot', {'email': email, 'lang': lang});

  Future<void> reset({required String code, required String email, required String password}) =>
      api.post('/v1/account/reset', {'code': code, 'email': email, 'password': password});

  Future<void> _enter(Map<String, dynamic> j) async {
    api.token = j['token'] as String;
    await safe.write(api.token);
    await notebook.storage.setMeta('email', j['email'] as String);
    await notebook.storage.setMeta('admin', j['admin'] == true ? '1' : null);
    await notebook.moveTo(j['space'] as String);
    notifyListeners();
  }

  /// Leaves the account. What is not saved yet would be lost: the caller asks first.
  Future<void> signOut({bool tellServer = true}) async {
    if (tellServer) {
      try {
        await api.post('/v1/account/sign-out');
      } on ApiError {
        // Signing out always works on the phone.
      }
    }
    api.token = null;
    await safe.write(null);
    await notebook.storage.setMeta('email', null);
    await notebook.storage.setMeta('admin', null);
    await notebook.wipe();
    notifyListeners();
  }

  Future<void> deleteForever(String password) async {
    await api.post('/v1/account/delete', {'password': password});
    await signOut(tellServer: false);
  }
}
