import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/lock_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/me/lock_view.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:stacked_services/stacked_services.dart';

class AsakimApp extends StatefulWidget {
  const AsakimApp({super.key});

  @override
  State<AsakimApp> createState() => _AsakimAppState();
}

class _AsakimAppState extends State<AsakimApp> with WidgetsBindingObserver {
  final LockService _lock = locator<LockService>();
  final _messages = MessageObserver();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) _lock.left(DateTime.now());
    if (state == AppLifecycleState.resumed) {
      _lock.back(DateTime.now());
      unawaited(locator<Sync>().run());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ledger = locator<LedgerService>();
    return ListenableBuilder(
      listenable: Listenable.merge([ledger, _lock]),
      builder: (context, _) => MaterialApp(
        title: 'Asakim',
        debugShowCheckedModeBanner: false,
        theme: asakimTheme(),
        locale: Locale(ledger.lang),
        supportedLocales: Texts.supportedLocales,
        localizationsDelegates: const [
          Texts.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        scaffoldMessengerKey: messenger,
        navigatorKey: StackedService.navigatorKey,
        navigatorObservers: [_messages],
        onGenerateRoute: StackedRouter().onGenerateRoute,
        builder: (context, child) => AnnotatedRegion(
          value: phoneBars,
          child: Stack(
            children: [
              // Behind the code, nothing can be read, not even by a screen reader.
              ExcludeSemantics(
                excluding: _lock.closed,
                child: ExcludeFocus(excluding: _lock.closed, child: child!),
              ),
              if (_lock.closed)
                Positioned.fill(
                  child: HeroControllerScope.none(
                    child: Navigator(onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => const LockView())),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
