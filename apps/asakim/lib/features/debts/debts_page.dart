import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class DebtsViewModel extends LedgerModel {
  DebtsViewModel() : super(locator<LedgerService>());

  List<Debt> get owed => ledger.books.owedToMe;
  List<Debt> get owe => ledger.books.iOwe;
  int sum(List<Debt> l) => l.fold(0, (a, d) => a + d.amount);
}

/// Who owes me, whom I owe, since when.
class DebtsPage extends StackedView<DebtsViewModel> {
  const DebtsPage({super.key});

  @override
  DebtsViewModel viewModelBuilder(BuildContext context) => DebtsViewModel();

  @override
  Widget builder(BuildContext context, DebtsViewModel m, Widget? child) {
    final t = context.t;
    final l = m.ledger;
    Widget row(Debt d) {
      final late = d.due != null && d.due!.compareTo(l.today) < 0;
      final sheet = l.notebook.find(d.sheet);
      return ARow(
        title: l.contact(d.contact)?.name ?? (sheet == null ? t.someone : Sheet(sheet).title),
        sub: [
          if (d.due != null) late ? t.lateSince(context.dayInside(d.due!)) : t.promised(context.dayInside(d.due!))
          else if (d.since != null) t.sinceDays(daysBetween(d.since!, l.today)),
          if (l.mine.length > 1) d.businesses.map((b) => l.business(b)?.name).whereType<String>().join(', '),
        ].where((x) => x.isNotEmpty).join(' · '),
        leading: AFace(l.contact(d.contact)?.name ?? '?'),
        value: l.money(d.amount),
        valueColor: late ? Tone.bad : null,
        onTap: d.contact != null
            ? () => unawaited(nav.navigateToContactView(id: d.contact!))
            : d.sheet != null
            ? () => unawaited(nav.navigateToSheetView(id: d.sheet!))
            : null,
      );
    }

    final between = l.books.between;
    return APage(
      title: t.tabDebts,
      children: [
        ASection(
          t.owedToYou,
          top: 0,
          action: m.owed.isEmpty ? null : Text(l.money(m.sum(m.owed)), style: Type.big),
          children: m.owed.isEmpty ? [AEmpty(t.nobodyOwes)] : [for (final d in m.owed) row(d)],
        ),
        ASection(
          t.youOweOthers,
          action: m.owe.isEmpty ? null : Text(l.money(m.sum(m.owe)), style: Type.big),
          children: m.owe.isEmpty ? [AEmpty(t.youOweNobody)] : [for (final d in m.owe) row(d)],
        ),
        if (between.isNotEmpty)
          ASection(
            t.betweenBusinesses,
            children: [
              for (final e in between.entries)
                ARow(
                  title: t.owesTo(l.business(e.key.$2)?.name ?? '', l.business(e.key.$1)?.name ?? ''),
                  strong: false,
                  value: l.money(e.value),
                  onTap: () => unawaited(
                    nav.navigateToMoveFormView(
                      drafts: [
                        Draft(type: MoveType.transfer, business: e.key.$2, toBusiness: e.key.$1, amount: e.value, toBox: l.boxes().firstOrNull?.rec.id),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 20),
        ARow(
          title: t.oldDebt,
          sub: t.oldDebtHint,
          leading: const Icon(Icons.history, color: Tone.brand),
          onTap: () => unawaited(nav.navigateToMoveFormView(drafts: [Draft(type: MoveType.openDebt)])),
        ),
        ARow(
          title: t.allContacts,
          sub: t.contactsCount(l.contacts().length),
          leading: const Icon(Icons.people_outline, color: Tone.brand),
          trailing: const Icon(Icons.chevron_right, color: Tone.soft),
          onTap: () => unawaited(nav.navigateToContactsView()),
        ),
      ],
    );
  }
}
