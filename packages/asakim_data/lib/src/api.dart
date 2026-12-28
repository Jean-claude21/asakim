import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Why a call to the server did not work. The screen writes the sentence.
class ApiError implements Exception {
  const ApiError(this.code, [this.status = 0]);

  final String code;
  final int status;
  bool get offline => code == 'offline';

  @override
  String toString() => 'ApiError($code, $status)';
}

/// Talks to the Asakim server.
class Api {
  Api(this.base, {http.Client? client, this.token}) : _http = client ?? http.Client();

  final String base;
  final http.Client _http;
  String? token;

  Future<Map<String, dynamic>> post(String path, [Map<String, dynamic> body = const {}, Duration wait = const Duration(seconds: 30)]) =>
      _call('POST', path, jsonEncode(body), wait);
  Future<Map<String, dynamic>> get(String path) => _call('GET', path, null, const Duration(seconds: 20));

  Future<Map<String, dynamic>> _call(String method, String path, String? body, Duration wait) async {
    final http.Response r;
    try {
      final q = http.Request(method, Uri.parse('$base$path'));
      q.headers['content-type'] = 'application/json';
      if (token != null) q.headers['authorization'] = 'Bearer $token';
      if (body != null) q.body = body;
      r = await http.Response.fromStream(await _http.send(q).timeout(wait)).timeout(wait);
    } on Object {
      throw const ApiError('offline');
    }
    Object? j;
    try {
      j = jsonDecode(utf8.decode(r.bodyBytes));
    } on FormatException {
      j = null;
    }
    final m = j is Map ? j.cast<String, dynamic>() : <String, dynamic>{};
    if (r.statusCode >= 400) throw ApiError(m['error'] as String? ?? 'server', r.statusCode);
    return m;
  }
}
