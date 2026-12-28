import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/speech_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/log/answer_card.dart';
import 'package:asakim/features/log/voice_button.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// Say or type what was done, or ask a question. It opens the same form as the buttons.
class SentenceBar extends StatefulWidget {
  const SentenceBar({this.business, this.replace = false, super.key});

  final String? business;

  /// True when the form takes the place of the current page.
  final bool replace;

  @override
  State<SentenceBar> createState() => _SentenceBarState();
}

class _SentenceBarState extends State<SentenceBar> {
  String _said = '';
  bool _busy = false;
  bool _lost = false;
  Answer? _answer;

  Future<void> _read() async {
    if (_said.trim().isEmpty || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _lost = false;
      _answer = null;
    });
    final u = await locator<SpeechService>().read(_said, business: widget.business);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _answer = u.answer;
      _lost = u.empty;
      if (!u.empty) _said = '';
    });
    if (u.drafts.isEmpty) return;
    if (widget.replace) {
      await nav.replaceWithMoveFormView(drafts: u.drafts, heard: true);
    } else {
      await nav.navigateToMoveFormView(drafts: u.drafts, heard: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.side),
          child: AInput(
            value: _said,
            label: t.logSay,
            hint: t.logHint,
            onChanged: (v) => _said = v,
            onDone: () => unawaited(_read()),
            suffix: _busy
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : VoiceButton(
                    onText: (v) {
                      setState(() => _said = v);
                      unawaited(_read());
                    },
                    fallback: () => unawaited(_read()),
                  ),
          ),
        ),
        if (_lost)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 10, Gap.side, 0),
            child: Semantics(liveRegion: true, child: Text(t.logLost, style: Type.small.copyWith(color: Tone.bad))),
          ),
        if (_answer != null) Padding(padding: const EdgeInsets.only(top: 14), child: AnswerCard(_answer!)),
      ],
    );
  }
}
