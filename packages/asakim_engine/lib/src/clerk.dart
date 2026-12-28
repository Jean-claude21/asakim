import 'package:asakim_engine/src/catalog.dart';
import 'package:asakim_engine/src/draft.dart';
import 'package:asakim_engine/src/records.dart';
import 'package:asakim_engine/src/time.dart';

/// Turns a confirmed form into records. It never saves: the caller does, and can take it back.
class Clerk {
  Clerk({required this.space, required this.today, required this.find, this.author});

  final String space;
  final Day today;
  final Rec? Function(String? id) find;
  final String? author;

  int get _now => DateTime.now().millisecondsSinceEpoch;

  Rec _new(String kind, Map<String, dynamic> data, {String? business, String? id}) => Rec(
    id: id ?? newId(),
    kind: kind,
    space: space,
    business: business,
    author: author,
    data: {...data}..removeWhere((_, v) => v == null || v == '' || v == false),
  );

  Rec contact(String name, {String phone = '', bool supplier = false, String? business}) => _new(Kind.contact, {
    'name': name.trim(),
    'phone': phone.trim(),
    'supplier': supplier,
    'businesses': [?business],
  });

  /// The contact of a form, created or linked to this business when needed.
  (String?, List<Rec>) _who(String? id, String? fresh, String? business, {bool supplier = false}) {
    if (fresh != null && fresh.trim().isNotEmpty) {
      final c = contact(fresh, supplier: supplier, business: business);
      return (c.id, [c]);
    }
    final r = find(id);
    if (r == null) return (null, const []);
    final c = Contact(r);
    final link = business != null && !c.businesses.contains(business);
    final mark = supplier && !c.supplier;
    if (!link && !mark) return (r.id, const []);
    return (
      r.id,
      [
        r.put({
          if (link) 'businesses': [...c.businesses, business],
          if (mark) 'supplier': true,
        }),
      ],
    );
  }

  /// The records of a gesture. An order opens its sheet and writes the advance.
  List<Rec> commit(Draft d) {
    final supplier = d.type == MoveType.buy || d.type == MoveType.expense || d.type == MoveType.pay;
    final (who, people) = _who(d.contact, d.newContact, d.business, supplier: supplier);
    final out = [...people];
    if (d.order) {
      final sheet = _new(Kind.sheet, {
        'type': 'order',
        'title': d.label,
        'stage': 'new',
        'fields': <String, dynamic>{
          'contact': ?who,
          'amount': d.amount,
          if (d.cost > 0) 'cost': d.cost,
          'due': ?d.due,
          if (d.lines.isNotEmpty) 'lines': [for (final l in d.lines) l.toJson()],
        },
      }, business: d.business);
      return [
        ...out,
        sheet,
        if (d.paidNow > 0) _advance(sheet, who, d.paidNow, d.box, d.day ?? today),
      ];
    }
    var lines = d.lines;
    if (lines.isEmpty && (d.newItem ?? '').trim().isNotEmpty) {
      final each = d.newQty > 0 ? (d.amount / d.newQty).round() : 0;
      final item = _new(Kind.item, {
        'name': d.newItem!.trim(),
        if (d.type == MoveType.sell) 'price': each,
        if (d.type == MoveType.buy) 'cost': each,
        if (d.type == MoveType.make && d.cost > 0) 'cost': d.cost,
      }, business: d.business);
      out.add(item);
      lines = [Line(item: item.id, qty: d.newQty, amount: d.amount)];
    }
    final owes = {MoveType.sell, MoveType.buy, MoveType.expense}.contains(d.type);
    final whole = {MoveType.collect, MoveType.pay, MoveType.draw, MoveType.put, MoveType.transfer}.contains(d.type);
    final before = find(d.id);
    out.add(
      Rec(
        id: d.id ?? newId(),
        kind: Kind.move,
        space: space,
        business: d.business,
        author: before?.author ?? author,
        data: {
          'type': d.type.name,
          'day': d.day ?? today,
          'at': before?.data['at'] ?? _now,
          if (lines.isNotEmpty) 'lines': [for (final l in lines) l.toJson()],
          if (d.amount > 0) 'amount': d.amount,
          if (owes) 'paid': d.paidNow,
          if (d.type == MoveType.make) 'paid': d.amount,
          if (whole) 'paid': d.amount,
          'box': ?d.box,
          'toBox': ?d.toBox,
          'toBusiness': ?d.toBusiness,
          'contact': ?who,
          'sheet': ?d.sheet,
          if (owes && d.paidNow < d.amount) 'due': ?d.due,
          if (d.label.isNotEmpty) 'label': d.label,
          'category': ?d.category,
          'use': ?d.use,
          'group': ?before?.data['group'],
          'photo': ?d.photo,
          if (d.type == MoveType.countBox) 'counted': d.counted.round(),
          if (d.type == MoveType.countItem) 'countedQty': d.counted,
          if (d.type == MoveType.openDebt && d.iOwe) 'iOwe': true,
        },
      ),
    );
    return out;
  }

  /// One expense carried by several businesses. The parts always add up to the whole.
  List<Rec> share(Draft d, Map<String, int> parts) {
    final group = newId();
    final (who, people) = _who(d.contact, d.newContact, null, supplier: true);
    var left = d.paidNow;
    final out = [...people];
    for (final e in parts.entries) {
      if (e.value <= 0) continue;
      final paid = left < e.value ? left : e.value;
      left -= paid;
      out.add(
        _new(Kind.move, {
          'type': MoveType.expense.name,
          'day': d.day ?? today,
          'at': _now + out.length,
          'amount': e.value,
          'paid': paid,
          'box': d.box,
          'contact': who,
          'label': d.label,
          'category': d.category,
          'group': group,
        }, business: e.key),
      );
    }
    return out;
  }

  Rec _advance(Rec sheet, String? who, int amount, String? box, Day day) => _new(Kind.move, {
    'type': MoveType.collect.name,
    'day': day,
    'at': _now,
    'amount': amount,
    'paid': amount,
    'box': box,
    'sheet': sheet.id,
    'contact': who,
    'label': Sheet(sheet).title,
  }, business: sheet.business);

  /// Creates or corrects a sheet, with what was received the same day.
  List<Rec> sheet(
    SheetType type,
    String business,
    String title,
    Map<String, dynamic> fields, {
    Rec? before,
    String? newContact,
    int advance = 0,
    String? box,
  }) {
    final (who, people) = _who(fields['contact'] as String?, newContact, business);
    final clean = {...fields, 'contact': who}..removeWhere((_, v) => v == null || v == '' || v == 0 || v == false);
    final rec = before != null
        ? before.put({'title': title, 'fields': clean})
        : _new(Kind.sheet, {
            'type': type.key,
            'title': title,
            'stage': type.stages.firstOrNull?.key,
            'fields': clean,
            'log': [
              if (type.stages.isNotEmpty) {'stage': type.stages.first.key, 'day': today},
            ],
          }, business: business);
    return [...people, rec, if (advance > 0) _advance(rec, who, advance, box, today)];
  }

  /// Money received for a sheet.
  Rec receive(Rec sheet, int amount, String? box) => _advance(sheet, Sheet(sheet).contact, amount, box, today);

  /// Moves a sheet to a stage. Reaching the end of one that bills writes the sale.
  List<Rec> stage(Rec sheet, SheetType type, StageDef to, {int paid = 0, String? box, Day? due}) {
    final s = Sheet(sheet);
    final log = ((sheet.data['log'] as List?) ?? const []).toList()..add({'stage': to.key, 'day': today});
    final next = sheet.put({'stage': to.key, 'closed': to.end, 'log': log});
    return [
      next,
      if (to.end == 'done' && type.bills && s.amount > 0)
        _new(Kind.move, {
          'type': MoveType.sell.name,
          'day': today,
          'at': _now,
          'amount': s.amount,
          'paid': paid,
          'box': box,
          'sheet': sheet.id,
          'contact': s.contact,
          'label': s.title,
          'due': due,
          // Rented things come back: they are not sold.
          if (!type.holds && s.fields['lines'] != null) 'lines': s.fields['lines'],
        }, business: sheet.business),
    ];
  }

  /// Opens a closed sheet again and takes its sale back.
  List<Rec> reopen(Rec sheet, SheetType type, Iterable<Rec> moves) {
    final way = type.stages.where((s) => s.end == null).toList();
    return [
      sheet.put({'stage': way.lastOrNull?.key ?? type.stages.firstOrNull?.key, 'closed': null}),
      for (final m in moves)
        if (Move(m).sheet == sheet.id && Move(m).type == MoveType.sell) m.copy(deleted: true),
    ];
  }

  /// A new business, ready to use: its modules, the trade's own words, its boxes and first item.
  Rec business(Trade trade, String name, List<String> modules, {String? icon}) => _new(Kind.business, {
    'name': name.trim(),
    'trade': trade.key,
    'icon': icon ?? trade.icon,
    'modules': modules,
    'own': trade.own,
    'units': trade.units,
    'since': today,
  });

  Rec item(String business, String name, {int price = 0, int cost = 0, num opening = 0, String nature = 'product', String unit = ''}) =>
      _new(Kind.item, {
        'name': name.trim(),
        'price': price,
        'cost': cost,
        'opening': opening,
        'nature': nature,
        'unit': unit,
      }, business: business);

  Rec box(String name, String icon, int opening) => _new(Kind.box, {'name': name, 'icon': icon, 'opening': opening});

  Rec note(Rec on, {String text = '', String? photo}) => _new(Kind.note, {
    'on': on.id,
    'text': text,
    'photo': photo,
    'day': today,
    'at': _now,
  }, business: on.business);
}
