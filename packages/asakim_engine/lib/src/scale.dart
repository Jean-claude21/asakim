import 'package:asakim_engine/src/catalog.dart';
import 'package:asakim_engine/src/records.dart';

/// The same record for a currency that counts in another smallest unit: 500 stays 500.
///
/// Amounts are kept in the smallest unit, so going from the franc to the cedi multiplies them by 100.
Rec rescaled(Rec r, int from, int to, {Iterable<FieldDef> fields = const []}) {
  if (from == to) return r;
  Object? scale(Object? v) => v is num ? (v * to / from).round() : v;
  Map<String, dynamic> put(Map<dynamic, dynamic> m, Iterable<String> keys) => {
    for (final e in m.entries) e.key as String: keys.contains(e.key) ? scale(e.value) : e.value,
  };
  List<dynamic> lines(List<dynamic> v) => [for (final x in v) x is Map ? put(x, const ['amount']) : x];

  final keys = switch (r.kind) {
    Kind.item => const ['price', 'cost'],
    Kind.box => const ['opening'],
    Kind.move => const ['amount', 'paid', 'counted'],
    _ => const <String>[],
  };
  final data = put(r.data, keys);
  for (final k in const ['lines', 'recipe']) {
    if (data[k] case final List<dynamic> v) data[k] = lines(v);
  }
  if (data['fields'] case final Map<dynamic, dynamic> f) {
    final own = put(f, [for (final x in fields) if (x.type == FieldType.money) x.key]);
    for (final x in fields) {
      if (x.type == FieldType.items && own[x.key] is List) own[x.key] = lines(own[x.key] as List);
    }
    data['fields'] = own;
  }
  return r.copy(data: data);
}
