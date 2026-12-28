import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

String syncText(Texts t, SyncState s) => switch (s) {
  SyncState.off => t.syncOff,
  SyncState.saved => t.syncSaved,
  SyncState.waiting => t.syncWaiting,
  SyncState.busy => t.syncBusy,
  SyncState.offline => t.syncOffline,
};

/// Whether what was written is safe elsewhere.
class SyncDot extends StatelessWidget {
  const SyncDot({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = locator<Sync>();
    return ListenableBuilder(
      listenable: sync,
      builder: (context, _) => IconButton(
        tooltip: syncText(context.t, sync.state),
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        onPressed: () {
          if (sync.state == SyncState.off) {
            unawaited(nav.navigateToAccountView());
          } else {
            told(context, syncText(context.t, sync.state));
            unawaited(sync.run());
          }
        },
        icon: Icon(switch (sync.state) {
          SyncState.off => Icons.cloud_off_outlined,
          SyncState.saved => Icons.cloud_done_outlined,
          SyncState.waiting || SyncState.busy => Icons.cloud_upload_outlined,
          SyncState.offline => Icons.cloud_off_outlined,
        }, color: Tone.soft),
      ),
    );
  }
}
