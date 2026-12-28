import 'dart:async';
import 'dart:convert';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/l10n/gen/texts.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stacked_services/stacked_services.dart';

export 'package:asakim/l10n/gen/texts.dart';

/// Where the server and the public pages are.
const String siteUrl = String.fromEnvironment('ASAKIM_URL', defaultValue: 'https://asakim-staging.kete.digital');

final messenger = GlobalKey<ScaffoldMessengerState>();

LedgerService get ledgerNow => locator<LedgerService>();
NavigationService get nav => locator<NavigationService>();

extension Say on BuildContext {
  Texts get t => Texts.of(this);
  String get lang => Localizations.localeOf(this).languageCode;

  /// `Today`, `Tomorrow`, `sat. 2 January`.
  String day(Day d) {
    final today = ledgerNow.today;
    final n = daysBetween(today, d);
    if (n == 0) return t.today;
    if (n == 1) return t.tomorrow;
    if (n == -1) return t.yesterday;
    return date(d);
  }

  /// The date itself, even for today: « du 1 déc. au 28 déc. ».
  String date(Day d) {
    final today = ledgerNow.today;
    final x = dateOf(d);
    final f = x.year == dateOf(today).year || daysBetween(today, d).abs() < 60 ? DateFormat.MMMEd(lang) : DateFormat.yMMMd(lang);
    return f.format(x);
  }

  /// The same day inside a sentence: « depuis hier », « mer. 30 déc. ».
  String dayInside(Day d) => daysBetween(ledgerNow.today, d).abs() <= 1 ? day(d).toLowerCase() : day(d);

  String month(Day d) => DateFormat.MMMM(lang).format(dateOf(d));

  /// The text of the catalog, or the person's own words.
  String own(Object? v) => tr(v, lang);
}

bool _fresh = false;

/// A message leaves with the page it was about: it never covers the button of the next one.
class MessageObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null && !_fresh) messenger.currentState?.removeCurrentSnackBar();
  }
}

/// Says what was done, with a way back.
void told(BuildContext context, String text, [Undo? undo]) {
  _fresh = true;
  WidgetsBinding.instance.addPostFrameCallback((_) => _fresh = false);
  final t = context.t;
  final m = messenger.currentState;
  if (m == null) return;
  m.clearSnackBars();
  m.showSnackBar(
    SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 6),
      persist: false,
      action: undo == null
          ? null
          : SnackBarAction(label: t.undo, onPressed: () => unawaited(ledgerNow.undo(undo))),
    ),
  );
}

/// A clear yes before something that cannot be taken back.
Future<bool> confirm(BuildContext context, {required String title, required String body, required String yes}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.t.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: Tone.bad),
            child: Text(yes),
          ),
        ],
      ),
    ) ??
    false;

/// A field to pick a day.
class DayField extends StatelessWidget {
  const DayField({required this.value, required this.onChanged, this.quick = const [], this.past = false, super.key});

  final Day? value;
  final ValueChanged<Day?> onChanged;

  /// Days one touch away, counted from today.
  final List<int> quick;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final today = ledgerNow.today;
    final near = [for (final n in quick) addDays(today, n)];
    return AChips(
      children: [
        for (final d in near) AChip(context.day(d), on: value == d, onTap: () => onChanged(value == d ? null : d)),
        AChip(
          value != null && !near.contains(value) ? context.day(value!) : context.t.pickDay,
          icon: Icons.event_outlined,
          on: value != null && !near.contains(value),
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: dateOf(value ?? today),
              firstDate: DateTime(2015),
              lastDate: past ? dateOf(today) : DateTime(dateOf(today).year + 5),
            );
            if (d != null) onChanged(dayOf(d));
          },
        ),
      ],
    );
  }
}

/// Pictures are kept inside the ledger, already small.
ImageProvider? pictureOf(Object? data) {
  if (data is! String || data.isEmpty) return null;
  try {
    return MemoryImage(base64Decode(data));
  } on FormatException {
    return null;
  }
}

class PageBack extends StatelessWidget {
  const PageBack({required this.title, required this.children, this.sub, this.actions = const [], this.bottom, super.key});

  final String title;
  final String? sub;
  final List<Widget> actions;
  final List<Widget> children;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: APage(
      title: title,
      sub: sub,
      back: () => Navigator.maybePop(context),
      backLabel: context.t.back,
      actions: actions,
      children: children,
    ),
    // In the scaffold's own place, so that a message appears above the action, never on it.
    bottomNavigationBar: bottom == null
        ? null
        : Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
            child: SafeArea(top: false, child: ABottom(child: bottom!)),
          ),
  );
}
