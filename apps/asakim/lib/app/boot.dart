import 'dart:convert';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/device.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/lock_service.dart';
import 'package:asakim/core/speech_service.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:flutter/services.dart';

/// Puts the services in place. Tests pass their own storage, network and clock.
Future<void> boot({
  required Storage storage,
  required Api api,
  TokenSafe safe = const PhoneSafe(),
  Device device = const Device(),
  Catalog? catalog,
  DateTime Function()? now,
}) async {
  await setupLocator();
  final cat = catalog ??
      Catalog((jsonDecode(await rootBundle.loadString('packages/asakim_engine/data/catalog.json')) as Map).cast());
  final notebook = Notebook(storage);
  final ledger = LedgerService(notebook, cat, now: now);
  final account = Account(api, notebook, safe);
  locator
    ..registerSingleton<LedgerService>(ledger)
    ..registerSingleton<Api>(api)
    ..registerSingleton<Account>(account)
    ..registerSingleton<Sync>(Sync(notebook, account))
    ..registerSingleton<SpeechService>(SpeechService(ledger, api, account))
    ..registerSingleton<Device>(device)
    ..registerSingleton<LockService>(LockService(storage));
}
