import 'dart:math';

import 'package:asakim_engine/src/time.dart';

final Random _random = Random.secure();

/// A random identifier, safe to create on two phones without a network.
String newId() {
  const chars = '0123456789abcdefghijklmnopqrstuvwxyz';
  return List.generate(20, (_) => chars[_random.nextInt(36)]).join();
}

/// Everything Asakim keeps is a record: a kind and its data. New kinds need no new table.
class Rec {
  Rec({
    required this.id,
    required this.kind,
    required this.space,
    this.business,
    Map<String, dynamic>? data,
    DateTime? updatedAt,
    this.deleted = false,
    this.author,
  }) : data = data ?? {},
       updatedAt = updatedAt ?? DateTime.now().toUtc();

  factory Rec.fromJson(Map<String, dynamic> j) => Rec(
    id: j['id'] as String,
    kind: j['kind'] as String,
    space: j['space'] as String,
    business: j['business'] as String?,
    data: (j['data'] as Map).cast<String, dynamic>(),
    updatedAt: DateTime.parse(j['updatedAt'] as String),
    deleted: j['deleted'] as bool? ?? false,
    author: j['author'] as String?,
  );

  final String id;
  final String kind;

  /// The person's whole ledger this record belongs to.
  final String space;

  /// The business it belongs to, or null when it is shared by all of them.
  final String? business;
  final Map<String, dynamic> data;
  final DateTime updatedAt;
  final bool deleted;
  final String? author;

  Rec copy({Map<String, dynamic>? data, bool? deleted, String? space, String? author, DateTime? updatedAt}) => Rec(
    id: id,
    kind: kind,
    space: space ?? this.space,
    business: business,
    data: data ?? this.data,
    updatedAt: updatedAt ?? DateTime.now().toUtc(),
    deleted: deleted ?? this.deleted,
    author: author ?? this.author,
  );

  /// The same record with some data changed. A null value removes the key.
  Rec put(Map<String, dynamic> changes) {
    final next = {...data, ...changes}..removeWhere((_, v) => v == null);
    return copy(data: next);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind,
    'space': space,
    if (business != null) 'business': business,
    'data': data,
    'updatedAt': updatedAt.toIso8601String(),
    if (deleted) 'deleted': true,
    if (author != null) 'author': author,
  };
}

/// The record kinds of the engine.
abstract final class Kind {
  static const business = 'business';
  static const item = 'item';
  static const contact = 'contact';
  static const box = 'box';
  static const move = 'move';
  static const sheet = 'sheet';
  static const note = 'note';
  static const settings = 'settings';
}

/// The gestures. This list is the fixed part of Asakim.
enum MoveType {
  sell,
  buy,
  make,
  collect,
  pay,
  expense,
  draw,
  put,
  transfer,
  countBox,
  countItem,
  openDebt;

  static MoveType? of(String? name) {
    for (final t in values) {
      if (t.name == name) return t;
    }
    return null;
  }

  bool get moneyIn => this == sell || this == collect || this == put;
}

int _int(Object? v) => v is num ? v.round() : 0;

/// A line of a gesture: an item, how much, and for what amount in all.
class Line {
  const Line({required this.item, this.qty = 1, this.amount = 0});

  factory Line.fromJson(Map<String, dynamic> j) =>
      Line(item: j['item'] as String, qty: j['qty'] as num? ?? 1, amount: _int(j['amount']));

  final String item;
  final num qty;
  final int amount;

  Map<String, dynamic> toJson() => {'item': item, 'qty': qty, 'amount': amount};
}

List<Line> linesOf(Object? v) => [
  if (v is List)
    for (final x in v)
      if (x is Map && x['item'] is String) Line.fromJson(x.cast()),
];

/// A typed view over a `move` record.
extension type Move(Rec rec) {
  MoveType? get type => MoveType.of(rec.data['type'] as String?);
  Day get day => rec.data['day'] as String? ?? dayOf(rec.updatedAt.toLocal());

  /// Order inside a day.
  int get at => _int(rec.data['at']);
  List<Line> get lines => linesOf(rec.data['lines']);
  int get amount => _int(rec.data['amount']);
  int get paid => _int(rec.data['paid']);
  String? get box => rec.data['box'] as String?;
  String? get toBox => rec.data['toBox'] as String?;
  String? get toBusiness => rec.data['toBusiness'] as String?;
  String? get contact => rec.data['contact'] as String?;
  String? get sheet => rec.data['sheet'] as String?;
  String? get category => rec.data['category'] as String?;
  String get label => rec.data['label'] as String? ?? '';
  Day? get due => rec.data['due'] as String?;

  /// `supply` for what is bought to make things.
  String? get use => rec.data['use'] as String?;

  /// Links the parts of one shared expense.
  String? get group => rec.data['group'] as String?;
  int get counted => _int(rec.data['counted']);
  num get countedQty => rec.data['countedQty'] as num? ?? 0;

  /// For an opening debt: true when the person owes it.
  bool get iOwe => rec.data['iOwe'] == true;
}

/// A typed view over an `item` record.
extension type Item(Rec rec) {
  String get name => rec.data['name'] as String? ?? '';
  String get unit => rec.data['unit'] as String? ?? '';
  int get price => _int(rec.data['price']);
  int get cost => _int(rec.data['cost']);
  num get opening => rec.data['opening'] as num? ?? 0;
  num get low => rec.data['low'] as num? ?? 0;

  /// `product`, `service` or `material`.
  String get nature => rec.data['nature'] as String? ?? 'product';
  bool get tracked => nature != 'service' && rec.data['tracked'] != false;
  List<Line> get recipe => linesOf(rec.data['recipe']);

  /// How many units one recipe gives.
  num get batch => rec.data['batch'] as num? ?? 1;
}

/// A typed view over a `contact` record.
extension type Contact(Rec rec) {
  String get name => rec.data['name'] as String? ?? '';
  String get phone => rec.data['phone'] as String? ?? '';
  bool get supplier => rec.data['supplier'] == true;
  List<String> get businesses => ((rec.data['businesses'] as List?) ?? const []).cast<String>();
}

/// A typed view over a `box` record: where money is kept.
extension type CashBox(Rec rec) {
  String get name => rec.data['name'] as String? ?? '';
  int get opening => _int(rec.data['opening']);
  String get icon => rec.data['icon'] as String? ?? 'cash';
}

/// A typed view over a `business` record.
extension type Business(Rec rec) {
  String get name => rec.data['name'] as String? ?? '';
  String get icon => rec.data['icon'] as String? ?? 'store';
  String? get trade => rec.data['trade'] as String?;
  List<String> get modules => ((rec.data['modules'] as List?) ?? const []).cast<String>();
  bool get archived => rec.data['archived'] == true;

  /// The person's own names, fields, stages and sections, by sheet type or kind.
  Map<String, dynamic> get own => ((rec.data['own'] as Map?) ?? const {}).cast<String, dynamic>();
  Map<String, dynamic> get labels => ((rec.data['labels'] as Map?) ?? const {}).cast<String, dynamic>();
  List<Map<String, dynamic>> get shortcuts => [
    for (final s in (rec.data['shortcuts'] as List?) ?? const []) (s as Map).cast<String, dynamic>(),
  ];
  bool has(String module) => modules.contains(module);
}

/// A typed view over a `sheet` record: an order, a delivery, a rental, or a section someone invented.
extension type Sheet(Rec rec) {
  String get type => rec.data['type'] as String? ?? '';
  String get title => rec.data['title'] as String? ?? '';
  String get stage => rec.data['stage'] as String? ?? '';
  Map<String, dynamic> get fields => ((rec.data['fields'] as Map?) ?? const {}).cast<String, dynamic>();
  /// `done` or `cancel` once the last stage is reached.
  String? get closed => rec.data['closed'] as String?;
  String? get contact => fields['contact'] as String?;
  int get amount => _int(fields['amount']);
  int get cost => _int(fields['cost']);
  Day? get due => (fields['due'] ?? fields['end'] ?? fields['start']) as String?;
}
