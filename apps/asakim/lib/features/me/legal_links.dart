import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/device.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// The legal pages, at the foot of every entry screen.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.side, 20, Gap.side, 0),
      child: Wrap(
        spacing: 20,
        children: [
          for (final (k, n) in [('terms', t.terms), ('privacy', t.privacy), ('notice', t.legalNotice)])
            ALink(n, onTap: () => unawaited(locator<Device>().open('$siteUrl/legal/$k?lang=${context.lang}'))),
        ],
      ),
    );
  }
}
