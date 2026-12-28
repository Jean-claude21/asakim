import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class StartupViewModel extends LedgerModel {
  StartupViewModel() : super(locator<LedgerService>());

  /// Opens what is on the phone at once; the network comes after.
  Future<void> run() async {
    final account = locator<Account>();
    await account.open();
    final sync = locator<Sync>();
    if (ledger.all.isEmpty && account.signedIn) await sync.run();
    if (ledger.mine.isNotEmpty) await ledger.ensureBoxes();
    unawaited(sync.run());
    await nav.clearStackAndShow<void>(ledger.all.isEmpty ? Routes.firstDayView : Routes.homeView);
  }
}

class StartupView extends StackedView<StartupViewModel> {
  const StartupView({super.key});

  @override
  StartupViewModel viewModelBuilder(BuildContext context) => StartupViewModel();

  @override
  void onViewModelReady(StartupViewModel viewModel) =>
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(viewModel.run()));

  @override
  Widget builder(BuildContext context, StartupViewModel viewModel, Widget? child) =>
      const Scaffold(body: Center(child: AsakimLogo()));
}
