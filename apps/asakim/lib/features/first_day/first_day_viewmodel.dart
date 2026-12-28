import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/speech_service.dart';
import 'package:asakim_engine/asakim_engine.dart';

/// A business being prepared: nothing is written before the person says yes.
class Plan {
  Plan(this.trade, this.name, this.modules);

  final Trade trade;
  String name;
  Set<String> modules;
  String item = '';
  int price = 0;
  int cost = 0;
  num opening = 0;
}

enum FirstStep { choose, prepare, start }

/// Choosing, checking, starting. With words, with taps, with or without AI: the same plans.
class FirstDayViewModel extends LedgerModel {
  FirstDayViewModel({required this.first, LedgerService? ledger, SpeechService? speech})
    : _speech = speech ?? locator<SpeechService>(),
      super(ledger ?? locator<LedgerService>());

  /// False when someone who already uses Asakim adds a business.
  final bool first;
  final SpeechService _speech;

  FirstStep step = FirstStep.choose;
  int at = 0;
  String person = '';
  String said = '';
  bool notFound = false;
  final List<Trade> picked = [];
  Set<String> asked = {};
  Map<String, String> names = {};
  List<Plan> plans = [];
  final Map<String, int> money = {};
  bool nameMissing = false;

  Plan get plan => plans[at];
  List<Trade> get trades => ledger.catalog.trades;

  void toggle(Trade t) {
    picked.contains(t) ? picked.remove(t) : picked.add(t);
    notFound = false;
    notifyListeners();
  }

  Future<void> describe() async {
    if (said.trim().isEmpty) return;
    setBusy(true);
    final d = await _speech.describe(said);
    for (final k in d.trades) {
      final t = ledger.catalog.trade(k);
      if (!picked.contains(t)) picked.add(t);
    }
    asked = {...asked, ...d.modules};
    names = {...names, ...d.names};
    notFound = d.trades.isEmpty;
    setBusy(false);
  }

  /// The words of a person that belong to one trade: its name only when they pick one thing.
  String _name(Trade t) {
    final given = names[t.key] ?? '';
    if (given.isNotEmpty) return given;
    if (t.key == trades.last.key) return '';
    return ledger.text(t.label).split(',').first;
  }

  void prepare() {
    final known = {for (final p in plans) p.trade.key: p};
    plans = [
      for (final t in picked)
        known[t.key] ??
            Plan(t, _name(t), {
              ...t.modules,
              // What was said in one breath about several businesses is only proposed on the first.
              if (picked.length == 1) ...asked.where((m) => !(ledger.catalog.module(m)?.core ?? true)),
            }),
    ];
    at = 0;
    step = FirstStep.prepare;
    notifyListeners();
  }

  void rename(String v) {
    plan.name = v;
    nameMissing = false;
    notifyListeners();
  }

  void module(String key, bool on) {
    on ? plan.modules.add(key) : plan.modules.remove(key);
    notifyListeners();
  }

  void edit(void Function(Plan) f) {
    f(plan);
    notifyListeners();
  }

  /// True when everything is ready to be written.
  bool next() {
    if (plan.name.trim().isEmpty) {
      nameMissing = true;
      notifyListeners();
      return false;
    }
    if (at + 1 < plans.length) {
      at++;
      notifyListeners();
      return false;
    }
    if (!first) return true;
    step = FirstStep.start;
    notifyListeners();
    return false;
  }

  /// False when there is nothing before.
  bool back() {
    if (step == FirstStep.choose) return false;
    if (step == FirstStep.start) {
      step = FirstStep.prepare;
    } else if (at > 0) {
      at--;
    } else {
      step = FirstStep.choose;
    }
    notifyListeners();
    return true;
  }

  /// What was typed on this page keeps its figures too.
  Future<void> pickCurrency(Currency c) async {
    int same(int v) => v * c.unit ~/ ledger.currency.unit;
    for (final p in plans) {
      p
        ..price = same(p.price)
        ..cost = same(p.cost);
    }
    money.updateAll((_, v) => same(v));
    await ledger.setCurrency(c);
  }

  void setMoney(String box, int v) {
    money[box] = v;
    notifyListeners();
  }

  /// Writes the businesses and gives the first one.
  Future<String> create() async {
    final c = ledger.clerk();
    final out = <Rec>[];
    // In the order the person said them.
    var order = ledger.notebook.of(Kind.business).length;
    for (final p in plans) {
      final modules = [
        for (final m in ledger.catalog.modules)
          if (p.modules.contains(m.key)) m.key,
      ];
      final b = c.business(p.trade, p.name, modules).put({'order': order++});
      out.add(b);
      if (p.item.trim().isNotEmpty) {
        out.add(
          c.item(
            b.id,
            p.item,
            price: p.price,
            cost: p.cost,
            opening: p.modules.contains('stock') || p.modules.contains('rentals') ? p.opening : 0,
            nature: p.trade.nature,
            unit: p.trade.units.isEmpty ? '' : ledger.text(p.trade.units.first),
          ),
        );
      }
    }
    await ledger.ensureBoxes();
    for (final b in ledger.boxes()) {
      final v = money[b.icon] ?? 0;
      if (v > 0) out.add(b.rec.put({'opening': v}));
    }
    if (person.trim().isNotEmpty) await ledger.notebook.setSettings({'name': person.trim()});
    await ledger.save(out);
    return out.first.id;
  }
}
