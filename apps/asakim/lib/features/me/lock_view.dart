import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/lock_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Asks for the code, or makes one.
class LockView extends StatefulWidget {
  const LockView({this.create = false, super.key});

  final bool create;

  @override
  State<LockView> createState() => _LockViewState();
}

class _LockViewState extends State<LockView> {
  final _c = TextEditingController();
  String? _first;
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _done(String code) async {
    final t = context.t;
    final lock = locator<LockService>();
    _c.clear();
    if (widget.create) {
      if (_first == null) return setState(() => _first = code);
      if (_first != code) {
        return setState(() {
          _first = null;
          _error = t.codesDiffer;
        });
      }
      await lock.set(code);
      if (mounted) Navigator.pop(context);
      return;
    }
    final now = DateTime.now();
    if (!lock.open(code, now)) {
      final w = lock.wait(now);
      setState(() => _error = w > Duration.zero ? t.waitSeconds(w.inSeconds + 1) : t.wrongCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      body: APage(
        title: widget.create ? (_first == null ? t.chooseCode : t.repeatCode) : t.enterCode,
        brand: widget.create ? null : const AsakimLogo(),
        back: widget.create ? () => Navigator.pop(context) : null,
        backLabel: t.back,
        children: [
          AField(
            widget.create ? (_first == null ? t.fourFigures : t.repeatCode) : t.fourFigures,
            error: _error,
            hint: widget.create ? t.codeForgot : t.codeForgotHelp,
            child: TextField(
              controller: _c,
              autofocus: true,
              obscureText: true,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: Type.title.copyWith(letterSpacing: 12),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
              onChanged: (v) {
                if (v.length == 4) unawaited(_done(v));
              },
            ),
          ),
        ],
      ),
    );
  }
}
