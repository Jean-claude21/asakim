import 'package:asakim/core/ui.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// A password that can be shown.
class PasswordField extends StatefulWidget {
  const PasswordField({required this.label, required this.value, required this.onChanged, this.hint, this.error, this.fresh = false, super.key});

  final String label;
  final String value;
  final String? hint;
  final String? error;
  final bool fresh;
  final ValueChanged<String> onChanged;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _seen = false;

  @override
  Widget build(BuildContext context) => AField(
    widget.label,
    hint: widget.hint,
    error: widget.error,
    child: AInput(
      value: widget.value,
      onChanged: widget.onChanged,
      secret: !_seen,
      type: TextInputType.visiblePassword,
      hints: [if (widget.fresh) AutofillHints.newPassword else AutofillHints.password],
      suffix: IconButton(
        tooltip: _seen ? context.t.hidePassword : context.t.showPassword,
        onPressed: () => setState(() => _seen = !_seen),
        icon: Icon(_seen ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Tone.soft),
      ),
    ),
  );
}
