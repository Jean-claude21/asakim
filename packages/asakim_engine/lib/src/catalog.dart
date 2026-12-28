import 'package:asakim_engine/src/money.dart';
import 'package:asakim_engine/src/text.dart';

/// Reads a text of the catalog: `{"fr": …, "en": …}`, or a plain text a person typed.
String tr(Object? v, String lang) => switch (v) {
  final String s => s,
  final Map<dynamic, dynamic> m => (m[lang] ?? m['fr'] ?? '').toString(),
  _ => '',
};

typedef Json = Map<String, dynamic>;

List<Json> jsonList(Object? v) => [
  for (final x in (v as List?) ?? const []) (x as Map).cast<String, dynamic>(),
];

/// The kinds of field a sheet, an item or a contact can hold.
enum FieldType {
  text,
  long,
  number,
  money,
  date,
  time,
  choice,
  yesNo,
  contact,
  items,
  sheet,
  member;

  static FieldType of(String? n) => values.firstWhere((t) => t.name == n, orElse: () => text);

  /// The kinds a person can add by themselves.
  static const List<FieldType> custom = [text, long, number, money, date, time, choice, yesNo, contact];
}

class FieldDef {
  const FieldDef(this.json);

  final Json json;
  String get key => json['key'] as String;
  FieldType get type => FieldType.of(json['type'] as String?);
  Object? get label => json['label'];
  bool get required => json['required'] == true;

  /// Shown under "More details".
  bool get more => json['more'] == true;

  /// Added by the person.
  bool get own => json['own'] == true;
  List<Object?> get options => (json['options'] as List?)?.cast<Object?>() ?? const [];
  Object? get unit => json['unit'];

  /// For a link to another sheet: its type.
  String? get to => json['to'] as String?;
}

class StageDef {
  const StageDef(this.json);

  final Json json;
  String get key => json['key'] as String;
  Object? get label => json['label'];

  /// What a person presses to get there.
  Object? get action => json['action'] ?? json['label'];

  /// `done`, `cancel` or null.
  String? get end => json['end'] as String?;
}

class SheetType {
  const SheetType(this.json);

  final Json json;
  String get key => json['key'] as String;
  Object? get label => json['label'];
  Object? get plural => json['plural'] ?? json['label'];
  Object? get add => json['add'];
  Object? get titleLabel => json['title'];
  Object? get empty => json['empty'];
  String get icon => json['icon'] as String? ?? 'list';
  List<FieldDef> get fields => jsonList(json['fields']).map(FieldDef.new).toList();
  List<StageDef> get stages => jsonList(json['stages']).map(StageDef.new).toList();

  /// Its amount becomes a sale when it is done.
  bool get bills => json['bills'] == true;

  /// The items on it are away until it is done.
  bool get holds => json['holds'] == true;

  /// Made by the person.
  bool get own => json['own'] == true;

  FieldDef? field(String key) {
    for (final f in fields) {
      if (f.key == key) return f;
    }
    return null;
  }

  StageDef? stage(String key) {
    for (final s in stages) {
      if (s.key == key) return s;
    }
    return stages.isEmpty ? null : stages.first;
  }

  /// The stage after [key], leaving "cancelled" aside.
  StageDef? next(String key) {
    final way = stages.where((s) => s.end != 'cancel').toList();
    final i = way.indexWhere((s) => s.key == key);
    return i >= 0 && i + 1 < way.length ? way[i + 1] : null;
  }
}

class ModuleDef {
  const ModuleDef(this.json);

  final Json json;
  String get key => json['key'] as String;
  Object? get label => json['label'];
  Object? get question => json['question'];
  Object? get hint => json['hint'];
  String get icon => json['icon'] as String? ?? 'list';

  /// Always there.
  bool get core => json['core'] == true;

  /// The type of sheet it opens, if any.
  String? get sheet => json['sheet'] as String?;
}

class Trade {
  const Trade(this.json);

  final Json json;
  String get key => json['key'] as String;
  Object? get label => json['label'];
  Object? get example => json['example'];
  String get icon => json['icon'] as String? ?? 'store';
  List<String> get words => (json['words'] as List?)?.cast<String>() ?? const [];
  List<String> get modules => (json['modules'] as List?)?.cast<String>() ?? const [];
  List<Object?> get units => (json['units'] as List?)?.cast<Object?>() ?? const [];

  /// What its first item is: a product or a service.
  String get nature => json['nature'] as String? ?? 'product';
  Json get own => (json['own'] as Map?)?.cast<String, dynamic>() ?? const {};
  Object? get itemExample => json['item'];
}

class Choice {
  const Choice(this.key, this.label, this.icon);
  factory Choice.fromJson(Json j) => Choice(j['key'] as String, j['label'], j['icon'] as String? ?? 'list');
  final String key;
  final Object? label;
  final String icon;
}

/// Everything that differs between two businesses, as data.
class Catalog {
  Catalog(this.json);

  final Json json;

  late final List<Currency> currencies = jsonList(json['currencies']).map(Currency.fromJson).toList();
  late final List<ModuleDef> modules = jsonList(json['modules']).map(ModuleDef.new).toList();
  late final List<SheetType> sheetTypes = jsonList(json['sheets']).map(SheetType.new).toList();
  late final List<Trade> trades = jsonList(json['trades']).map(Trade.new).toList();
  late final List<Choice> expenses = jsonList(json['expenses']).map(Choice.fromJson).toList();
  late final List<Choice> draws = jsonList(json['draws']).map(Choice.fromJson).toList();
  late final List<Json> boxes = jsonList(json['boxes']);
  late final List<Json> offers = jsonList(json['offers']);

  Currency currency(String? code) =>
      currencies.firstWhere((c) => c.code == code, orElse: () => currencies.first);
  ModuleDef? module(String key) => modules.where((m) => m.key == key).firstOrNull;
  Trade trade(String? key) => trades.firstWhere((t) => t.key == key, orElse: () => trades.last);

  Object? categoryLabel(String key) =>
      [...expenses, ...draws].where((c) => c.key == key).firstOrNull?.label ?? key;

  /// The trades a sentence talks about, best first, and the modules it asks for. No AI.
  ({List<Trade> trades, Set<String> modules}) describe(String sentence) {
    final said = words(sentence);
    final text = ' ${said.join(' ')} ';
    final found = <Trade, int>{};
    for (final t in trades) {
      for (final w in t.words) {
        final k = words(w);
        final at = k.length > 1 ? text.indexOf(' ${k.join(' ')} ') : said.indexWhere((s) => sameWord(s, k.first));
        if (at >= 0) {
          found[t] = k.length > 1 ? at ~/ 5 : at;
          break;
        }
      }
    }
    final asked = {
      for (final m in modules)
        if (((m.json['words'] as List?) ?? const []).cast<String>().any(
          (w) => said.any((s) => s.startsWith(w)),
        ))
          m.key,
    };
    final sorted = found.keys.toList()..sort((a, b) => found[a]!.compareTo(found[b]!));
    return (trades: sorted, modules: asked);
  }
}
