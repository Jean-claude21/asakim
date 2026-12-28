import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';

enum Missing { business, item, amount, who, order, sameBox }

enum Warn { stock, cash }

/// How a gesture is paid.
enum PayWay { all, part, later }

/// The one form behind every gesture, whoever fills it: a touch, a sentence, the AI.
class MoveFormViewModel extends LedgerModel {
  MoveFormViewModel(this.drafts, {LedgerService? ledger}) : super(ledger ?? locator<LedgerService>()) {
    _open();
  }

  final List<Draft> drafts;
  int at = 0;
  Set<Missing> missing = {};
  bool details = false;

  /// Businesses that carry a shared expense, with their part.
  Map<String, int> parts = {};
  bool sharing = false;

  /// The person changed the amount by hand: lines no longer decide it.
  bool _typed = false;

  Draft get d => drafts[at];
  bool get editing => d.id != null;
  bool get last => at + 1 >= drafts.length;
  bool get seller => ledger.isSeller(d.business);
  bool get asksItems => {MoveType.sell, MoveType.buy, MoveType.make, MoveType.countItem}.contains(d.type);
  bool get owes => {MoveType.sell, MoveType.buy, MoveType.expense}.contains(d.type) && !d.order;
  bool get asksBusiness =>
      !editing && {MoveType.sell, MoveType.buy, MoveType.make, MoveType.expense, MoveType.countItem}.contains(d.type) && choices.length > 1;

  void _open() {
    final all = choices;
    if (d.business == null && all.length == 1 && d.type != MoveType.countBox && d.type != MoveType.transfer) {
      d.business = all.first.rec.id;
    }
    _typed = editing || d.amount > 0;
    if (!_typed) _sum();
    d.box ??= _usualBox();
    if (d.type == MoveType.transfer && d.toBox == null) {
      d.toBox = ledger.boxes().where((b) => b.rec.id != d.box).firstOrNull?.rec.id;
    }
    _supply();
    details = editing && (d.label.isNotEmpty || d.photo != null);
    sharing = false;
    parts = {};
    missing = {};
  }

  /// Who keeps no goods buys to make or to serve.
  void _supply() {
    if (d.type != MoveType.buy || editing || d.business == null || d.lines.isNotEmpty || d.newItem != null) return;
    if (!(ledger.business(d.business)?.has('stock') ?? false) && items.isEmpty) d.use = 'supply';
  }

  /// Where this kind of gesture makes sense.
  List<Business> get choices => [
    for (final b in ledger.all)
      if (!(ledger.isSeller(b.rec.id) && d.type != MoveType.sell && d.type != MoveType.collect))
        if (d.type != MoveType.make || b.has('making') || b.rec.id == d.business) b,
  ];

  /// What a sentence gave and this form does not show yet.
  String get alsoHeard => [
    if (d.business == null && d.newItem != null) '${formatQty(d.newQty)} ${d.newItem}',
    if (way == PayWay.all && (d.contact != null || d.newContact != null)) d.newContact ?? ledger.contact(d.contact)?.name,
  ].nonNulls.join(' · ');

  List<Item> get items {
    if (d.business == null) return const [];
    final l = ledger.items(d.business!);
    return switch (d.type) {
      MoveType.sell => l.where((i) => i.nature != 'material').toList(),
      MoveType.countItem => l.where((i) => i.tracked).toList(),
      MoveType.make => l.where((i) => i.nature == 'product').toList(),
      _ => l.where((i) => i.nature != 'service').toList(),
    };
  }

  String? _usualBox() {
    final boxes = ledger.boxes(d.business);
    if (boxes.isEmpty) return null;
    final last = ledger.booksOf(d.business).moves.reversed
        .map((r) => Move(r).box)
        .firstWhere((b) => boxes.any((x) => x.rec.id == b), orElse: () => null);
    return last ?? boxes.first.rec.id;
  }

  void set(void Function(Draft) f) {
    f(d);
    missing = {};
    notifyListeners();
  }

  void pickBusiness(String id) => set((d) {
    if (d.business == id) return;
    // What was said before the business was known stays: it is only looked up in the business chosen.
    final said = d.business == null ? d.newItem : null;
    final known = said == null ? null : ledger.items(id).where((i) => plain(i.name) == plain(said)).firstOrNull;
    d
      ..business = id
      ..lines = [if (known != null) Line(item: known.rec.id, qty: d.newQty, amount: d.amount)]
      ..newItem = known == null ? said : null;
    if (!_typed && said == null) d.amount = 0;
    if (!ledger.boxes(id).any((b) => b.rec.id == d.box)) d.box = _usualBox();
    _supply();
  });

  int priceOf(Item i) => switch (d.type) {
    MoveType.sell => i.price,
    MoveType.buy => i.cost > 0 ? i.cost : ledger.booksOf(d.business).unitCost(i.rec.id),
    _ => 0,
  };

  void setLines(List<Line> lines) => set((d) {
    d
      ..lines = lines
      ..newItem = null;
    _typed = false;
    _sum();
  });

  void setFresh(String? name, num qty) => set((d) {
    d
      ..newItem = name
      ..newQty = qty
      ..lines = [];
  });

  void _sum() {
    if (d.type != MoveType.sell && d.type != MoveType.buy) return;
    if (d.lines.isNotEmpty) d.amount = d.lines.fold(0, (a, l) => a + l.amount);
  }

  void setAmount(int v) => set((d) {
    _typed = true;
    d.amount = v;
    if (sharing) _split();
    // The parts follow the whole, so a price agreed on the spot is kept per item.
    final sum = d.lines.fold(0, (a, l) => a + l.amount);
    if (d.lines.isEmpty) return;
    var left = v;
    final n = d.lines.length;
    d.lines = [
      for (final (i, l) in d.lines.indexed)
        Line(
          item: l.item,
          qty: l.qty,
          amount: i == n - 1 ? left : () {
            final part = sum > 0 ? (v * l.amount / sum).round() : v ~/ n;
            left -= part;
            return part;
          }(),
        ),
    ];
  });

  PayWay get way => d.paid != null && d.paid! > 0 && d.paid! < d.amount
      ? PayWay.part
      : _part
      ? PayWay.part
      : d.credit
      ? PayWay.later
      : PayWay.all;
  bool _part = false;

  void setWay(PayWay w) => set((d) {
    _part = w == PayWay.part;
    d
      ..credit = w != PayWay.all
      ..paid = w == PayWay.part ? 0 : null;
    if (w == PayWay.all) d.due = null;
  });

  void toggleDetails() {
    details = !details;
    notifyListeners();
  }

  // -- a shared expense -------------------------------------------------------------------------

  bool get canShare => !editing && d.type == MoveType.expense && ledger.mine.length > 1;

  void setSharing(bool on) {
    sharing = on;
    parts = on ? {for (final b in ledger.mine) b.rec.id: 0} : {};
    if (on) _split();
    missing = {};
    notifyListeners();
  }

  void togglePart(String id) {
    parts = {...parts};
    parts.containsKey(id) ? parts.remove(id) : parts[id] = 0;
    _split();
    notifyListeners();
  }

  void _split() {
    final n = parts.length;
    if (n == 0) return;
    var i = 0;
    parts = {for (final k in parts.keys) k: d.amount ~/ n + (i++ < d.amount % n ? 1 : 0)};
  }

  // -- what deserves a word, without blocking ---------------------------------------------------

  Set<Warn> get warnings {
    if (seller) return const {};
    final b = ledger.booksOf(d.business);
    final before = editing ? ledger.notebook.find(d.id) : null;
    final out = <Warn>{};
    if (d.type == MoveType.sell && !d.order && d.business != null && (ledger.business(d.business)?.has('stock') ?? false)) {
      final old = before == null ? const <Line>[] : Move(before).lines;
      for (final l in d.lines) {
        final i = ledger.item(l.item);
        final had = old.where((o) => o.item == l.item).fold<num>(0, (a, o) => a + o.qty);
        if (i != null && i.tracked && b.counted(l.item) && l.qty > b.stock(l.item) + had) out.add(Warn.stock);
      }
    }
    final leaves = switch (d.type) {
      MoveType.buy || MoveType.expense => d.paidNow,
      MoveType.pay || MoveType.draw || MoveType.transfer || MoveType.make => d.amount,
      _ => 0,
    };
    final had = before == null || Move(before).box != d.box ? 0 : Move(before).paid;
    // The boxes of someone else's ledger are not ours to judge.
    if (d.box != null && ledger.isMine(d.business) && leaves > 0 && leaves > b.box(d.box!) + had) out.add(Warn.cash);
    return out;
  }

  Set<Missing> _check() {
    final needsBusiness = asksItems || (d.type == MoveType.expense && !sharing);
    final hasItem = d.lines.any((l) => l.qty > 0) || (d.newItem ?? '').trim().isNotEmpty;
    final hasWho = d.contact != null || (d.newContact ?? '').trim().isNotEmpty;
    return {
      if (needsBusiness && d.business == null) Missing.business,
      if (sharing && parts.isEmpty) Missing.business,
      if ({MoveType.make, MoveType.countItem}.contains(d.type) && !hasItem) Missing.item,
      if (d.order && d.label.trim().isEmpty) Missing.order,
      if (!{MoveType.make, MoveType.countBox, MoveType.countItem}.contains(d.type) && d.amount <= 0) Missing.amount,
      if (!hasWho &&
          ((owes && d.paidNow < d.amount) ||
              d.order ||
              d.type == MoveType.openDebt ||
              (d.type == MoveType.collect && d.sheet == null) ||
              d.type == MoveType.pay))
        Missing.who,
      if (d.type == MoveType.transfer && d.box == d.toBox && d.toBusiness == null) Missing.sameBox,
    };
  }

  /// Writes the gesture. Null when something is missing, said beside its field.
  Future<Undo?> commit() async {
    missing = _check();
    if (missing.isNotEmpty) {
      notifyListeners();
      return null;
    }
    d.lines = d.lines.where((l) => l.qty > 0).toList();
    if (d.type == MoveType.sell && (d.newItem ?? '').trim().isNotEmpty && d.label.isEmpty) d.label = '';
    setBusy(true);
    final c = ledger.clerk(d.business);
    final undo = await ledger.save(sharing ? c.share(d, parts) : c.commit(d));
    setBusy(false);
    return undo;
  }

  void next() {
    at++;
    _part = false;
    _open();
    notifyListeners();
  }
}
