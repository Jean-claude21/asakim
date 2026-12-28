import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim_engine/asakim_engine.dart';

class TodayViewModel extends LedgerModel {
  TodayViewModel({LedgerService? ledger}) : super(ledger ?? locator<LedgerService>());

  Period get month => Period.month(ledger.today);
  Report get whole => ledger.books.report(period: month);
  Report of(Business b) => ledger.booksOf(b.rec.id).report(business: b.rec.id, period: month);
  List<Business> get mine => ledger.mine;
  List<Business> get shared => ledger.shared;
  List<Sheet> get due => ledger.dueToday();
  int get owed => ledger.books.owedToMe.fold(0, (a, d) => a + d.amount);
  int get owe => ledger.books.iOwe.fold(0, (a, d) => a + d.amount);

  /// The next work when nothing is due today.
  Sheet? get upcoming => ledger.agenda().firstOrNull;

  /// One thing at a time: too much advice is no advice.
  Insight? get insight {
    if (ledger.books.moves.length < 3) return null;
    return ledger.advisor.insights().where((i) => i.kind != InsightKind.best).firstOrNull;
  }

  ({String business, String module})? get offer => ledger.advisor.offer(refused: ledger.refused);

  Future<void> accept(String business, String module) =>
      ledger.save([ledger.business(business)!.withModule(module, on: true)]);
  Future<void> refuse(String business, String module) => ledger.refuse(business, module);

  /// What is sold most often, and what the person pinned: one touch away.
  List<Item> get quick {
    final from = Period(addDays(ledger.today, -30), ledger.today);
    final out = <String, num>{};
    for (final b in ledger.all) {
      for (final s in b.shortcuts) {
        if (s['item'] is String) out[s['item'] as String] = 1 << 30;
      }
    }
    for (final space in {ledger.notebook.space, for (final s in ledger.notebook.shared) s.id}) {
      final books = ledger.notebook.books(space);
      for (final f in books.facts.values) {
        if (!from.has(f.day)) continue;
        for (final i in f.items.keys) {
          out[i] = (out[i] ?? 0) + 1;
        }
      }
    }
    if (out.isEmpty) {
      // Nothing sold yet: the first items show the way.
      for (final b in ledger.all) {
        for (final i in ledger.items(b.rec.id).take(2)) {
          out[i.rec.id] = 1;
        }
      }
    }
    final ids = out.keys.toList()..sort((a, b) => out[b]!.compareTo(out[a]!));
    return [
      for (final id in ids)
        if (ledger.item(id) case final Item i when !i.rec.deleted && i.price > 0 && ledger.business(i.rec.business)?.archived == false) i,
    ].take(4).toList();
  }

  Draft sale(Item i) => Draft(
    type: MoveType.sell,
    business: i.rec.business,
    lines: [Line(item: i.rec.id, amount: i.price)],
    amount: i.price,
  );
}
