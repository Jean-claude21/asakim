import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/files.dart';
import 'package:asakim/core/speech_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:record/record.dart';

/// Hold nothing, just press to speak and press again to stop. Shown only when a voice can be read.
class VoiceButton extends StatefulWidget {
  const VoiceButton({required this.onText, required this.fallback, super.key});

  final ValueChanged<String> onText;

  /// Without voice, the same place sends what was typed.
  final VoidCallback fallback;

  @override
  State<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends State<VoiceButton> {
  AudioRecorder? _rec;
  bool _on = false;
  bool _wait = false;
  Timer? _limit;

  @override
  void dispose() {
    _limit?.cancel();
    unawaited(_rec?.dispose());
    super.dispose();
  }

  Future<void> _press() async {
    if (_on) return _stop();
    final t = context.t;
    try {
      final r = _rec ??= AudioRecorder();
      if (!await r.hasPermission()) {
        if (mounted) told(context, t.micRefused);
        return;
      }
      await r.start(
        const RecordConfig(encoder: kIsWeb ? AudioEncoder.opus : AudioEncoder.aacLc, bitRate: 48000, sampleRate: 16000, numChannels: 1),
        path: kIsWeb ? '' : '${tempFolder()}/asakim_voice.m4a',
      );
      _limit = Timer(const Duration(seconds: 45), () => unawaited(_stop()));
      setState(() => _on = true);
    } on Object {
      if (mounted) told(context, t.micFailed);
    }
  }

  Future<void> _stop() async {
    _limit?.cancel();
    final t = context.t;
    setState(() {
      _on = false;
      _wait = true;
    });
    try {
      final path = await _rec!.stop();
      if (path != null) {
        final bytes = await _bytes(path);
        final api = locator<SpeechService>();
        final text = await api.transcribe(bytes, kIsWeb ? 'audio/webm' : 'audio/mp4');
        if (text.isEmpty) {
          if (mounted) told(context, t.voiceEmpty);
        } else {
          widget.onText(text);
        }
      }
    } on ApiError catch (e) {
      if (mounted) told(context, e.offline ? t.voiceOffline : t.aiFailed);
    } on Object {
      if (mounted) told(context, t.micFailed);
    } finally {
      if (mounted) setState(() => _wait = false);
    }
  }

  Future<Uint8List> _bytes(String path) async {
    if (kIsWeb) return (await http.get(Uri.parse(path))).bodyBytes;
    return readFile(path);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    if (_wait) {
      return const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (!locator<SpeechService>().smart) {
      return IconButton(tooltip: t.understand, onPressed: widget.fallback, icon: const Icon(Icons.arrow_forward, color: Tone.brand));
    }
    return IconButton(
      tooltip: _on ? t.stopTalking : t.talk,
      onPressed: () => unawaited(_press()),
      icon: Icon(_on ? Icons.stop_circle : Icons.mic_none, color: _on ? Tone.bad : Tone.brand),
    );
  }
}
