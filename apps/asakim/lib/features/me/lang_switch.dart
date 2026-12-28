import 'dart:async';

import 'package:asakim/core/ui.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// French or English, at the top of every entry screen.
class LangSwitch extends StatelessWidget {
  const LangSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final other = context.lang == 'fr' ? ('en', 'English') : ('fr', 'Français');
    return TextButton.icon(
      onPressed: () => unawaited(ledgerNow.setLang(other.$1)),
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: Tone.brand),
      icon: const Icon(Icons.language, size: 18),
      label: Text(other.$2, style: Type.strong.copyWith(fontSize: 14, color: Tone.brand)),
    );
  }
}
