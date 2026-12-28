import 'package:hive_ce/hive.dart';

/// Where records and small settings of the device are written.
abstract interface class Storage {
  Map<String, String> readAll();
  Future<void> write(Map<String, String> entries);
  Future<void> remove(Iterable<String> keys);
  String? meta(String key);
  Future<void> setMeta(String key, String? value);
}

class HiveStorage implements Storage {
  HiveStorage._(this._records, this._meta);

  static Future<HiveStorage> open({String name = 'asakim'}) async => HiveStorage._(
    await Hive.openBox<String>('${name}_records'),
    await Hive.openBox<String>('${name}_meta'),
  );

  final Box<String> _records;
  final Box<String> _meta;

  @override
  Map<String, String> readAll() => {for (final k in _records.keys) k as String: _records.get(k)!};

  @override
  Future<void> write(Map<String, String> entries) => _records.putAll(entries);

  @override
  Future<void> remove(Iterable<String> keys) => _records.deleteAll(keys);

  @override
  String? meta(String key) => _meta.get(key);

  @override
  Future<void> setMeta(String key, String? value) => value == null ? _meta.delete(key) : _meta.put(key, value);
}

class MemoryStorage implements Storage {
  final Map<String, String> records = {};
  final Map<String, String> metas = {};

  @override
  Map<String, String> readAll() => {...records};

  @override
  Future<void> write(Map<String, String> entries) async => records.addAll(entries);

  @override
  Future<void> remove(Iterable<String> keys) async => keys.forEach(records.remove);

  @override
  String? meta(String key) => metas[key];

  @override
  Future<void> setMeta(String key, String? value) async =>
      value == null ? metas.remove(key) : metas[key] = value;
}
