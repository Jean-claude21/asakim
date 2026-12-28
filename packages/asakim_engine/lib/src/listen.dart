import 'package:asakim_engine/src/catalog.dart';
import 'package:asakim_engine/src/draft.dart';
import 'package:asakim_engine/src/money.dart';
import 'package:asakim_engine/src/records.dart';
import 'package:asakim_engine/src/text.dart';
import 'package:asakim_engine/src/time.dart';

/// What the listener needs to know to recognise names.
class Hearing {
  Hearing({
    required this.catalog,
    required this.currency,
    required this.today,
    this.businesses = const [],
    this.items = const [],
    this.contacts = const [],
    this.boxes = const [],
    this.current,
    this.iOwe = const {},
  });

  final Catalog catalog;
  final Currency currency;
  final Day today;
  final List<Business> businesses;
  final List<Item> items;
  final List<Contact> contacts;
  final List<CashBox> boxes;

  /// The business on screen, used when the sentence names none.
  final String? current;

  /// Contacts the person owes money to.
  final Set<String> iOwe;
}

const _numbers = {
  'un': 1, 'une': 1, 'deux': 2, 'trois': 3, 'quatre': 4, 'cinq': 5, 'six': 6, 'sept': 7, 'huit': 8, 'neuf': 9, //
  'dix': 10, 'onze': 11, 'douze': 12, 'quinze': 15, 'vingt': 20, 'trente': 30, 'quarante': 40, 'cinquante': 50,
  'cent': 100, 'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5, 'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10,
  'eleven': 11, 'twelve': 12, 'twenty': 20, 'thirty': 30, 'forty': 40, 'fifty': 50,
};

const _weekdays = [
  ['lundi', 'monday'], ['mardi', 'tuesday'], ['mercredi', 'wednesday'], ['jeudi', 'thursday'], //
  ['vendredi', 'friday'], ['samedi', 'saturday'], ['dimanche', 'sunday'],
];

final Map<MoveType, RegExp> _verbs = {
  MoveType.sell: RegExp(r'\b(vendu|vends|vendre|sold|sell)\b'),
  MoveType.buy: RegExp(r'\b(achete|achetee|acheter|achat|rachete|bought|buy)\b'),
  MoveType.make: RegExp(r'\b(fabrique|produit|prepare|cousu|cuisine|recolte|made|produced|cooked)\b'),
  MoveType.collect: RegExp(
    r"\bm'? ?a (paye|donne|rembourse|verse|envoye|regle)|\b(recu|encaisse|received|paid me|gave me)\b",
  ),
  MoveType.draw: RegExp(r'\b(pris|prends|retire|took|withdrew)\b'),
  MoveType.put: RegExp(r'\b(ajoute|remis|mis) .*(caisse|poche)|\bput .*(cash|box)'),
  MoveType.expense: RegExp(r'\b(paye|depense|regle|paid|spent)\b'),
};
final RegExp _order = RegExp(r'\b(commande|commander|veut|voudrait|wants|ordered|order)\b');
final RegExp _later = RegExp(
  r'\b(credit|demain|plus tard|doit|devra|owes|tomorrow|later|paiera|paie (le |la )?(semaine|lundi|mardi|mercredi|jeudi|vendredi|samedi|dimanche|fin)|pays? on|will pay)\b',
);

MoveType? _typeOf(String t) {
  // The longest story first: "m'a payé" is not "j'ai payé".
  if (_verbs[MoveType.collect]!.hasMatch(t) && !_verbs[MoveType.sell]!.hasMatch(t)) return MoveType.collect;
  for (final k in [MoveType.sell, MoveType.buy, MoveType.make, MoveType.put, MoveType.draw, MoveType.expense]) {
    if (_verbs[k]!.hasMatch(t)) return k;
  }
  if (RegExp(r"\bj'ai fait\b").hasMatch(t)) return MoveType.make;
  return null;
}

/// Splits a sentence where a new gesture starts.
List<String> splitGestures(String sentence) {
  final parts = sentence.split(RegExp(r'\s*(?:[;.!]\s+|,\s+|\s+(?:et|puis|and|then)\s+)', caseSensitive: false));
  final out = <String>[];
  for (final p in parts) {
    if (p.trim().isEmpty) continue;
    final t = plain(p);
    final own = _typeOf(t) != null || (_order.hasMatch(t) && !_typeStart(t));
    final belongs = out.isNotEmpty && RegExp(r'^(elle|il|she|he|on|they)\b').hasMatch(t.trim());
    if (out.isEmpty || (own && !belongs)) {
      out.add(p.trim());
    } else {
      out[out.length - 1] = '${out.last}, ${p.trim()}';
    }
  }
  return out;
}

bool _typeStart(String t) => RegExp(r'^(pour|for)\b').hasMatch(t);

/// Understands everyday sentences, in French and English, on the phone and without AI.
List<Draft> listen(String sentence, Hearing h) => [
  for (final s in splitGestures(sentence))
    if (_one(s, h) case final Draft d) d,
];

class _Number {
  _Number(this.value, this.start, this.end);
  final num value;
  final int start;
  final int end;
}

List<_Number> _numbersIn(String t) {
  final out = <_Number>[];
  for (final m in RegExp(r'\d{1,3}(?:[ .\u00a0\u202f]\d{3})+|\d+(?:[.,]\d{1,2})?').allMatches(t)) {
    final raw = m[0]!;
    final grouped = RegExp(r'^\d{1,3}(?:[ .\u00a0\u202f]\d{3})+$').hasMatch(raw);
    var v = grouped ? num.parse(raw.replaceAll(RegExp(r'\D'), '')) : num.parse(raw.replaceAll(',', '.'));
    var end = m.end;
    final after = RegExp(r'^\s*(mille|k|thousand)\b').firstMatch(t.substring(end));
    if (after != null) {
      v *= 1000;
      end += after.end;
    }
    out.add(_Number(v, m.start, end));
  }
  for (final m in RegExp('[a-z]+').allMatches(t)) {
    final v = _numbers[m[0]];
    if (v == null) continue;
    final next = RegExp(r'^\s+(mille|thousand)\b').firstMatch(t.substring(m.end));
    out.add(_Number(next == null ? v : v * 1000, m.start, m.end + (next?.end ?? 0)));
  }
  return out..sort((a, b) => a.start.compareTo(b.start));
}

/// The day a sentence speaks about, after [today].
Day? dayIn(String t, Day today) {
  if (RegExp(r'\b(apres-demain|apres demain|after tomorrow)\b').hasMatch(t)) return addDays(today, 2);
  if (RegExp(r'\b(demain|tomorrow)\b').hasMatch(t)) return addDays(today, 1);
  if (RegExp(r"\b(aujourd'hui|ce soir|today|tonight)\b").hasMatch(t)) return today;
  if (RegExp(r'\b(semaine prochaine|next week)\b').hasMatch(t)) return addDays(today, 7);
  if (RegExp(r'\b(fin du mois|end of the month)\b').hasMatch(t)) return Period.month(today).to;
  final inDays = RegExp(r'\b(?:dans|in) (\d+) (?:jours|days)').firstMatch(t);
  if (inDays != null) return addDays(today, int.parse(inDays[1]!));
  for (var i = 0; i < 7; i++) {
    if (_weekdays[i].any((w) => RegExp('\\b$w\\b').hasMatch(t))) {
      final gap = (i + 1 - dateOf(today).weekday) % 7;
      return addDays(today, gap == 0 ? 7 : gap);
    }
  }
  return null;
}

Draft? _one(String s, Hearing h) {
  final t = plain(s);
  final said = words(s);
  final order = _order.hasMatch(t) && _typeOf(t) != MoveType.sell && _typeOf(t) != MoveType.buy;
  final type = order ? MoveType.sell : _typeOf(t);
  if (type == null) return null;

  final item = _bestItem(said, h);
  var business = item?.rec.business;
  business ??= h.businesses.where((b) => words(b.name).any((w) => w.length > 2 && said.any((x) => sameWord(x, w)))).firstOrNull?.rec.id;
  business ??= order ? h.businesses.where((b) => b.has('orders')).firstOrNull?.rec.id : null;
  business ??= h.current;

  final contact = h.contacts.where((c) {
    final n = words(c.name);
    return n.isNotEmpty && n.every(said.contains) || n.isNotEmpty && n.first.length > 2 && said.contains(n.first);
  }).firstOrNull;
  final newContact = contact == null ? _newName(s, h) : null;

  final ns = _numbersIn(t);
  num? qty;
  num? amount;
  num? paid;
  var each = false;
  for (final n in ns) {
    final before = t.substring(0, n.start).trimRight();
    final after = t.substring(n.end);
    final money =
        RegExp(r'^\s*(f\b|fcfa|cfa|francs?|cedis?|naira|euros?|dollars?|€|\$|₦)').hasMatch(after) ||
        RegExp(r'\b(a|pour|for|at|donne|paye|verse|avance|prix|coute|gave|paid|spent|depense|pris|took|dois|doit|owes)$').hasMatch(before);
    final given = RegExp(r'\b(donne|verse|avance|avancee|deja paye|a paye|gave|paid|advance)( de| of)?$').hasMatch(before);
    if (given && (type == MoveType.sell) && (amount != null || order)) {
      paid = n.value;
    } else if (qty == null && !money && (n.value < 1000 || amount != null)) {
      qty = n.value;
    } else if (amount == null && (money || n.value >= 50)) {
      amount = n.value;
      each = RegExp(r"^[^,]*\b(chacun|chacune|piece|l'unite|l'un|each|apiece)\b").hasMatch(after);
    } else {
      qty ??= n.value;
    }
  }
  final unit = h.currency.unit;
  var total = ((amount ?? 0) * unit).round();
  final count = qty ?? 1;
  if (item != null && type == MoveType.sell && total == 0 && !order) total = (item.price * count).round();
  if (item != null && type == MoveType.sell && count > 1 && amount != null) {
    if (each || (item.price > 0 && total <= item.price * 1.2)) total = (total * count).round();
  } else if (each && count > 1) {
    total = (total * count).round();
  }

  final credit = paid == null && (type == MoveType.sell || type == MoveType.buy || type == MoveType.expense) && _later.hasMatch(t) && !order;
  final box = _box(said, h);
  final d = Draft(
    type: type,
    business: business,
    contact: contact?.rec.id,
    newContact: newContact,
    amount: total,
    paid: order ? ((paid ?? 0) * unit).round() : (paid == null ? null : (paid * unit).round()),
    credit: credit,
    box: box,
    due: (credit || order) ? dayIn(t, h.today) : null,
    order: order,
  );
  if (item != null && !order && {MoveType.sell, MoveType.buy, MoveType.make}.contains(type)) {
    d.lines = [Line(item: item.rec.id, qty: count, amount: total)];
  } else {
    d.label = _label(s, h);
    if ({MoveType.sell, MoveType.make}.contains(type) && !order && d.label.isNotEmpty) {
      d
        ..newItem = d.label
        ..newQty = count;
    }
  }
  if (type == MoveType.expense || type == MoveType.draw) {
    final list = jsonList(h.catalog.json[type == MoveType.draw ? 'draws' : 'expenses']);
    d.category = list
        .where((c) => (c['words'] as List).cast<String>().any((w) => said.any((x) => sameWord(x, w))))
        .firstOrNull?['key'] as String?;
    // Paying someone you owe is settling a debt, not a new expense.
    if (type == MoveType.expense && contact != null && h.iOwe.contains(contact.rec.id)) d.type = MoveType.pay;
  }
  if (type == MoveType.buy && item == null) d.use = 'supply';
  return d;
}

Item? _bestItem(List<String> said, Hearing h) {
  Item? best;
  var score = 0.0;
  for (final i in h.items) {
    final n = words(i.name).where((w) => w.length > 2).toList();
    if (n.isEmpty) continue;
    final hit = n.where((w) => said.any((x) => sameWord(x, w))).length;
    if (hit == 0) continue;
    final s = hit + hit / n.length + (i.rec.business == h.current ? .1 : 0);
    if (s > score) {
      best = i;
      score = s;
    }
  }
  return best;
}

String? _box(List<String> said, Hearing h) {
  for (final b in h.boxes) {
    final w = jsonList(h.catalog.json['boxes']).where((x) => x['icon'] == b.icon).expand((x) => (x['words'] as List).cast<String>());
    if (words(b.name).any((n) => n.length > 3 && said.contains(n)) || w.any(said.contains)) return b.rec.id;
  }
  return null;
}

const _notNames = {
  'j', 'je', 'il', 'elle', 'on', 'nous', 'pour', 'demain', 'mobile', 'money', 'momo', 'credit', 'i', 'he', 'she', 'the', 'la', 'le', //
};

String? _newName(String s, Hearing h) {
  final m = RegExp(
    r"(?:^|\s)(?:à|a|pour|chez|de|to|for|from)\s+((?:[A-ZÉÈÀÂÎÔÇ][\wéèêëàâîïôöûüç'-]+)(?:\s+[A-ZÉÈÀÂÎÔÇ][\wéèêëàâîïôöûüç'-]+)?)",
  ).firstMatch(s);
  var name = m?[1];
  name ??= RegExp(r"^([A-ZÉÈÀÂÎÔÇ][\wéèêëàâîïôöûüç-]+)\s+(?:m'a|a commandé|veut|voudrait|wants|ordered|paid me|gave me)").firstMatch(s)?[1];
  if (name == null) return null;
  final p = plain(name);
  if (_notNames.contains(p) || _weekdays.any((w) => w.contains(p))) return null;
  if (h.businesses.any((b) => sameWord(plain(b.name), p)) || h.items.any((i) => words(i.name).any((w) => sameWord(w, p)))) return null;
  return name;
}

/// What is left of the sentence once the verb, the numbers and the names are gone.
String _label(String s, Hearing h) {
  var x = s;
  final verb = RegExp(
    r'^.*?(vendu|acheté|achete|rachete|racheté|payé|paye|dépensé|depense|pris|retiré|fabriqué|produit|préparé|cousu|récolté|commandé|commande|commander|veut|voudrait|fait|sold|bought|paid|spent|took|made|wants|ordered|order(?:ed)?)\s*',
    caseSensitive: false,
  ).firstMatch(x);
  if (verb != null) x = x.substring(verb.end);
  x = x.split(RegExp(r'\s*,\s*|\s+(?:à crédit|on credit|avec|with|chez|from)\s+', caseSensitive: false)).first;
  x = x
      .replaceAll(RegExp(r'\s+(?:à|pour|a|for|at|to)\s+[\d].*$', caseSensitive: false), '')
      .replaceAll(RegExp(r'\s+(?:à|pour|for|to)\s+[A-ZÉÈÀ].*$'), '')
      .replaceAll(RegExp(r'\s+(?:pour|for|by)\s+(?:demain|tomorrow|le|la|lundi|mardi|mercredi|jeudi|vendredi|samedi|dimanche|monday|tuesday|wednesday|thursday|friday|saturday|sunday).*$', caseSensitive: false), '')
      .replaceAll(RegExp(r'\d[\d\s.\u00a0\u202f]*\s*(?:f\b|fcfa|francs?|cfa)?', caseSensitive: false), ' ')
      .trim()
      .replaceFirst(RegExp(r"^(?:du|de la|de l'|de|des|le|la|les|l'|un|une|pour|the|a|some|for)\s+", caseSensitive: false), '')
      .replaceAll(RegExp(r'\s+(?:pour|for|à|to)$'), '')
      .trim();
  for (final k in _numbers.keys) {
    if (plain(x).startsWith('$k ')) x = x.substring(k.length + 1);
  }
  return x.length > 60 ? '' : capitalize(x.trim());
}
