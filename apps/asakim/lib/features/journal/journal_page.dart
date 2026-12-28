import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/journal/move_row.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

enum Flow { all, income, outcome }

class JournalViewModel extends LedgerModel {
  JournalViewModel({this.business}) : super(locator<LedgerService>());

  String? business;
  Flow flow = Flow.all;
  String said = '';
  int shown = 60;

  void set(void Function() f) {
    f();
    shown = 60;
    notifyListeners();
  }

  void more() {
    shown += 100;
    notifyListeners();
  }

  /// The last ones first.
  List<Move> found(String Function(Move) title) {
    final spaces = {ledger.notebook.space, for (final s in ledger.notebook.shared) s.id};
    final q = plain(said);
    final list = [
      for (final s in spaces)
        for (final r in ledger.notebook.books(s).moves)
          if ((business == null || r.business == business) && _flows(Move(r)) && (q.isEmpty || _says(Move(r), q, title))) Move(r),
    ];
    return list..sort((a, b) {
      final d = b.day.compareTo(a.day);
      return d != 0 ? d : b.at.compareTo(a.at);
    });
  }

  bool _flows(Move m) => switch (flow) {
    Flow.all => true,
    Flow.income => m.type!.moneyIn,
    Flow.outcome => {MoveType.buy, MoveType.pay, MoveType.expense, MoveType.draw}.contains(m.type),
  };

  bool _says(Move m, String q, String Function(Move) title) =>
      plain('${title(m)} ${m.label} ${ledger.contact(m.contact)?.name ?? ''} ${m.amount}').contains(q);
}

/// Everything written, day by day. Also the history of one business.
class JournalPage extends StackedView<JournalViewModel> {
  const JournalPage({this.business, this.back = false, super.key});

  final String? business;
  final bool back;

  @override
  JournalViewModel viewModelBuilder(BuildContext context) => JournalViewModel(business: business);

  @override
  Widget builder(BuildContext context, JournalViewModel m, Widget? child) {
    final t = context.t;
    final all = m.found((x) => moveTitle(context, x));
    final list = all.take(m.shown).toList();
    final many = m.ledger.all.length > 1;
    Day? day;
    return APage(
      title: t.tabJournal,
      sub: back ? m.ledger.business(m.business)?.name : null,
      back: back ? () => Navigator.pop(context) : null,
      backLabel: t.back,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 12),
          child: AInput(value: m.said, label: t.search, hint: t.searchHint, onChanged: (v) => m.set(() => m.said = v)),
        ),
        AFilterBar(
          children: [
            AChip(t.all, on: m.flow == Flow.all && (m.business == null || back), onTap: () => m.set(() {
              m.flow = Flow.all;
              if (!back) m.business = null;
            })),
            AChip(t.moneyIn, on: m.flow == Flow.income, onTap: () => m.set(() => m.flow = m.flow == Flow.income ? Flow.all : Flow.income)),
            AChip(t.moneyOut, on: m.flow == Flow.outcome, onTap: () => m.set(() => m.flow = m.flow == Flow.outcome ? Flow.all : Flow.outcome)),
            if (many && !back)
              for (final b in m.ledger.all)
                AChip(b.name, on: m.business == b.rec.id, onTap: () => m.set(() => m.business = m.business == b.rec.id ? null : b.rec.id)),
          ],
        ),
        const SizedBox(height: 8),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: AEmpty(m.said.isEmpty && m.flow == Flow.all && m.business == null ? t.journalEmpty : t.nothingFound),
          ),
        for (final x in list) ...[
          if (x.day != day)
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.side, 18, Gap.side, 2),
              child: Semantics(header: true, child: Text(context.day(day = x.day), style: Type.heading)),
            ),
          MoveRow(x, withBusiness: many && m.business == null),
        ],
        if (all.length > list.length)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 14, Gap.side, 0),
            child: AButton(t.seeMore, outlined: true, onTap: m.more),
          ),
      ],
    );
  }
}

class HistoryView extends StatelessWidget {
  const HistoryView({required this.business, super.key});

  final String business;

  @override
  Widget build(BuildContext context) => Scaffold(body: JournalPage(business: business, back: true));
}
