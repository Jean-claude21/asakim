import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/debts/debts_page.dart';
import 'package:asakim/features/home/today_page.dart';
import 'package:asakim/features/journal/journal_page.dart';
import 'package:asakim/features/me/me_page.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class HomeViewModel extends LedgerModel {
  HomeViewModel() : super(locator<LedgerService>());

  int tab = 0;

  void go(int i) {
    tab = i;
    notifyListeners();
  }
}

class HomeView extends StackedView<HomeViewModel> {
  const HomeView({super.key});

  @override
  HomeViewModel viewModelBuilder(BuildContext context) => HomeViewModel();

  @override
  Widget builder(BuildContext context, HomeViewModel m, Widget? child) {
    final t = context.t;
    return PopScope(
      canPop: m.tab == 0,
      onPopInvokedWithResult: (done, _) {
        if (!done) m.go(0);
      },
      child: Scaffold(
        body: switch (m.tab) {
          1 => const JournalPage(),
          2 => const DebtsPage(),
          3 => const MePage(),
          _ => TodayPage(openDebts: () => m.go(2)),
        },
        bottomNavigationBar: ATabs(
          at: m.tab,
          onTap: m.go,
          items: [
            (Icons.home_outlined, t.tabHome),
            (Icons.format_list_bulleted, t.tabJournal),
            (Icons.people_outline, t.tabDebts),
            (Icons.person_outline, t.tabMe),
          ],
          main: (Icons.add, t.tabLog, () => unawaited(nav.navigateToLogView())),
        ),
      ),
    );
  }
}
