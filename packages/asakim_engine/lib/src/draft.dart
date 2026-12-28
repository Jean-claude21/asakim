import 'package:asakim_engine/src/records.dart';
import 'package:asakim_engine/src/time.dart';

/// A form not yet confirmed. A person, a plain sentence and the AI all fill the same one.
class Draft {
  Draft({
    required this.type,
    this.business,
    List<Line>? lines,
    this.newItem,
    this.newQty = 1,
    this.amount = 0,
    this.paid,
    this.credit = false,
    this.box,
    this.toBox,
    this.toBusiness,
    this.contact,
    this.newContact,
    this.due,
    this.label = '',
    this.category,
    this.use,
    this.sheet,
    this.day,
    this.order = false,
    this.cost = 0,
    this.counted = 0,
    this.iOwe = false,
    this.photo,
    this.id,
  }) : lines = lines ?? [];

  /// Reads what a model answered. Anything unknown to this ledger is dropped, never guessed.
  static Draft? fromJson(Map<String, dynamic> j, {required bool Function(String kind, String id) knows}) {
    final type = MoveType.of(j['type'] as String?);
    if (type == null) return null;
    String? ref(String kind, Object? id) => id is String && id.isNotEmpty && knows(kind, id) ? id : null;
    String? text(Object? v) => v is String && v.trim().isNotEmpty ? v.trim() : null;
    int money(Object? v) => v is num && v > 0 ? v.round() : 0;
    final day = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    final due = text(j['due']);
    return Draft(
      type: type,
      business: ref(Kind.business, j['business']),
      lines: linesOf(j['lines']).where((l) => knows(Kind.item, l.item) && l.qty > 0).toList(),
      newItem: text(j['newItem']),
      newQty: j['newQty'] is num && (j['newQty'] as num) > 0 ? j['newQty'] as num : 1,
      amount: money(j['amount']),
      paid: j['paid'] is num ? money(j['paid']) : null,
      credit: j['credit'] == true,
      box: ref(Kind.box, j['box']),
      contact: ref(Kind.contact, j['contact']),
      newContact: text(j['newContact']),
      due: due != null && day.hasMatch(due) ? due : null,
      label: text(j['label']) ?? '',
      category: text(j['category']),
      order: j['order'] == true,
      cost: money(j['cost']),
    );
  }

  /// Reads a gesture already written, to correct it.
  factory Draft.of(Move m) => Draft(
    id: m.rec.id,
    type: m.type!,
    business: m.rec.business,
    lines: m.lines,
    amount: m.amount,
    // Paid in full stays paid in full when the amount is corrected.
    paid: m.paid < m.amount ? m.paid : null,
    credit: m.paid < m.amount && (m.type == MoveType.sell || m.type == MoveType.buy || m.type == MoveType.expense),
    box: m.box,
    toBox: m.toBox,
    toBusiness: m.toBusiness,
    contact: m.contact,
    due: m.due,
    label: m.label,
    category: m.category,
    use: m.use,
    sheet: m.sheet,
    day: m.day,
    counted: m.type == MoveType.countItem ? m.countedQty : m.counted,
    iOwe: m.iOwe,
    photo: m.rec.data['photo'] as String?,
  );

  /// The gesture being corrected, if any.
  final String? id;
  MoveType type;
  String? business;
  List<Line> lines;

  /// An item that is not in the ledger yet.
  String? newItem;
  num newQty;
  int amount;

  /// Paid now. Null means all of it, or nothing when [credit].
  int? paid;
  bool credit;
  String? box;
  String? toBox;
  String? toBusiness;
  String? contact;
  String? newContact;
  Day? due;
  String label;
  String? category;
  String? use;
  String? sheet;
  Day? day;

  /// Work to do for someone: opens an order, [paid] being the advance.
  bool order;
  int cost;

  /// What was really found when counting a box or an item.
  num counted;

  /// For a debt older than the ledger.
  bool iOwe;
  String? photo;

  int get paidNow => paid ?? (credit ? 0 : amount);
}
