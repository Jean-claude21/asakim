import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/device.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/speech_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/log/gestures.dart';
import 'package:asakim/features/log/sentence_bar.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class LogViewModel extends LedgerModel {
  LogViewModel(this.business) : super(locator<LedgerService>());

  final String? business;
  final SpeechService speech = locator<SpeechService>();
  bool lost = false;
  bool more = false;

  Business? get current => ledger.business(business);
  bool get seller => business != null ? ledger.isSeller(business) : ledger.onlySells;

  /// The gestures that make sense here, the most frequent first.
  List<MoveType> get gestures {
    if (seller) return const [MoveType.sell, MoveType.collect];
    final list = current == null ? ledger.all : [current!];
    final makes = list.any((b) => b.has('making'));
    return [
      MoveType.sell,
      MoveType.buy,
      if (makes) MoveType.make,
      MoveType.collect,
      MoveType.expense,
      if (current == null || ledger.isMine(business)) MoveType.draw,
    ];
  }

  List<MoveType> get rare {
    if (seller) return const [];
    final list = current == null ? ledger.all : [current!];
    return [
      if (ledger.books.iOwe.isNotEmpty) MoveType.pay,
      MoveType.transfer,
      MoveType.put,
      MoveType.countBox,
      if (list.any((b) => b.has('stock'))) MoveType.countItem,
    ];
  }

  void toggleMore() {
    more = !more;
    notifyListeners();
  }

  Future<List<Draft>> receipt(String picture) async {
    setBusy(true);
    try {
      final u = await speech.see(picture, business: business);
      lost = u.empty;
      return u.drafts;
    } finally {
      setBusy(false);
    }
  }
}

/// One place to say or touch what was just done.
class LogView extends StackedView<LogViewModel> {
  const LogView({this.business, super.key});

  final String? business;

  @override
  LogViewModel viewModelBuilder(BuildContext context) => LogViewModel(business);

  Future<void> _open(LogViewModel m, List<Draft> drafts) async {
    if (drafts.isEmpty) return;
    await nav.replaceWithMoveFormView(drafts: drafts, heard: true);
  }

  Future<void> _receipt(BuildContext context, LogViewModel m, {required bool camera}) async {
    final t = context.t;
    try {
      final p = await locator<Device>().picture(camera: camera);
      if (p == null) return;
      final drafts = await m.receipt(p);
      await _open(m, drafts);
    } on ApiError catch (e) {
      if (context.mounted) told(context, e.offline ? t.receiptOffline : t.aiFailed);
    }
  }

  void _pick(BuildContext context, LogViewModel m, MoveType g) =>
      unawaited(nav.replaceWithMoveFormView(drafts: [Draft(type: g, business: m.business)]));

  @override
  Widget builder(BuildContext context, LogViewModel m, Widget? child) {
    final t = context.t;
    Widget row(MoveType g) => ARow(
      title: gestureTitle(t, g),
      sub: gestureHint(t, g),
      leading: Icon(gestureIcon(g), color: Tone.brand),
      trailing: const Icon(Icons.chevron_right, color: Tone.soft),
      onTap: () => _pick(context, m, g),
    );
    return PageBack(
      title: t.logTitle,
      sub: m.current?.name,
      children: [
        SentenceBar(business: m.business, replace: true),
        if (m.lost)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 10, Gap.side, 0),
            child: Text(t.receiptLost, style: Type.small.copyWith(color: Tone.bad)),
          ),
        if (m.speech.smart && !m.seller)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 6, Gap.side, 0),
            child: Wrap(
              spacing: 24,
              children: [
                ALink(t.receiptPhoto, icon: Icons.photo_camera_outlined, onTap: () => _receipt(context, m, camera: true)),
                ALink(t.receiptPick, icon: Icons.image_outlined, onTap: () => _receipt(context, m, camera: false)),
              ],
            ),
          ),
        const SizedBox(height: 12),
        for (final g in m.gestures) row(g),
        if (m.rare.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.side),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ALink(
                m.more ? t.lessGestures : t.moreGestures,
                icon: m.more ? Icons.expand_less : Icons.expand_more,
                onTap: m.toggleMore,
              ),
            ),
          ),
        if (m.more)
          for (final g in m.rare) row(g),
      ],
    );
  }
}
