import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/src/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The one filled button of a screen, or an outlined one beside it.
class AButton extends StatelessWidget {
  const AButton(
    this.label, {
    required this.onTap,
    this.icon,
    this.outlined = false,
    this.danger = false,
    this.busy = false,
    this.wide = true,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool outlined;
  final bool danger;
  final bool busy;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final color = danger ? Tone.bad : Tone.brand;
    final off = onTap == null && !busy;
    final front = outlined ? (off ? Tone.soft : color) : Tone.paper;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Material(
        color: outlined ? Tone.paper : (off ? Tone.soft : color),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: outlined ? BorderSide(color: off ? Tone.strong : color, width: 1.5) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: wide ? 20 : 14, vertical: 10),
              child: Row(
                mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: front))
                  else if (icon != null)
                    Icon(icon, size: 20, color: front),
                  if (busy || icon != null) const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Type.strong.copyWith(color: front, fontSize: wide ? 16 : 15, height: 1.2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A short action written in the brand colour.
class ALink extends StatelessWidget {
  const ALink(this.label, {required this.onTap, this.icon, this.danger = false, this.end = false, super.key});

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool danger;

  /// Written against the right edge, under the figures.
  final bool end;
  ALink get atEnd => ALink(label, onTap: onTap, icon: icon, danger: danger, end: true, key: key);

  @override
  Widget build(BuildContext context) {
    final c = danger ? Tone.bad : Tone.brand;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: end ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (icon != null) ...[Icon(icon, size: 20, color: c), const SizedBox(width: 8)],
              Flexible(child: Text(label, style: Type.strong.copyWith(color: c, fontSize: 14))),
            ],
          ),
        ),
      ),
    );
  }
}

/// A choice among a few.
class AChip extends StatelessWidget {
  const AChip(this.label, {required this.on, required this.onTap, this.icon, super.key});

  final String label;
  final bool on;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: on,
    child: Material(
      color: on ? Tone.brandTint : Tone.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: on ? Tone.brand : Tone.strong, width: on ? 1.5 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: 20, color: on ? Tone.brand : Tone.soft), const SizedBox(width: 8)],
                Flexible(child: Text(label, style: on ? Type.strong.copyWith(color: Tone.brand) : Type.body)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Chips on several lines.
class AChips extends StatelessWidget {
  const AChips({required this.children, this.even = false, super.key});

  final List<Widget> children;

  /// Two columns of the same width, for a long list to run through with the eye.
  final bool even;

  @override
  Widget build(BuildContext context) => even
      ? Column(
          children: [
            for (var i = 0; i < children.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: children[i]),
                      const SizedBox(width: 8),
                      Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox()),
                    ],
                  ),
                ),
              ),
          ],
        )
      : Wrap(spacing: 8, runSpacing: 8, children: children);
}

/// Chips on one line that slides, for filters.
class AFilterBar extends StatelessWidget {
  const AFilterBar({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: Gap.side),
    child: Row(
      children: [
        for (final (i, c) in children.indexed) ...[if (i > 0) const SizedBox(width: 8), c],
      ],
    ),
  );
}

/// A label above its control.
class AField extends StatelessWidget {
  const AField(this.label, {required this.child, this.hint, this.error, super.key});

  final String label;
  final Widget child;
  final String? hint;
  final String? error;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Type.strong),
        const SizedBox(height: 8),
        child,
        if (hint != null && hint != error) Padding(padding: const EdgeInsets.only(top: 6), child: Text(hint!, style: Type.small)),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(liveRegion: true, child: Text(error!, style: Type.small.copyWith(color: Tone.bad))),
          ),
      ],
    ),
  );
}

/// A text input that follows the value it is given, without losing the cursor.
class AInput extends StatefulWidget {
  const AInput({
    required this.value,
    required this.onChanged,
    this.hint,
    this.label,
    this.lines = 1,
    this.type,
    this.autofocus = false,
    this.secret = false,
    this.suffix,
    this.onDone,
    this.hints,
    this.formatters,
    this.style,
    this.same,
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;

  /// Whether what is typed already says [value], written differently.
  final bool Function(String typed)? same;
  final String? hint;

  /// Read aloud when no [AField] names it.
  final String? label;
  final int lines;
  final TextInputType? type;
  final bool autofocus;
  final bool secret;
  final Widget? suffix;
  final VoidCallback? onDone;
  final Iterable<String>? hints;
  final List<TextInputFormatter>? formatters;
  final TextStyle? style;

  @override
  State<AInput> createState() => _AInputState();
}

class _AInputState extends State<AInput> {
  late final TextEditingController _c = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(AInput old) {
    super.didUpdateWidget(old);
    if (widget.value != _c.text && !(widget.same?.call(_c.text) ?? false)) {
      _c.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.label == null ? _field() : Semantics(label: widget.label, child: _field());

  Widget _field() => TextField(
    controller: _c,
    onChanged: widget.onChanged,
    maxLines: widget.lines,
    minLines: 1,
    keyboardType: widget.type ?? (widget.lines > 1 ? TextInputType.multiline : null),
    autofocus: widget.autofocus,
    obscureText: widget.secret,
    autofillHints: widget.hints,
    inputFormatters: widget.formatters,
    textCapitalization: widget.type == null ? TextCapitalization.sentences : TextCapitalization.none,
    textInputAction: widget.lines > 1 ? TextInputAction.newline : (widget.onDone == null ? TextInputAction.next : TextInputAction.done),
    onSubmitted: widget.onDone == null ? null : (_) => widget.onDone!(),
    style: widget.style ?? Type.body.copyWith(fontSize: 16),
    decoration: InputDecoration(hintText: widget.hint, suffixIcon: widget.suffix),
  );
}

/// An amount of money: digits grouped while typing, the currency always visible.
class AMoneyInput extends StatelessWidget {
  const AMoneyInput({
    required this.value,
    required this.currency,
    required this.onChanged,
    this.autofocus = false,
    this.label,
    super.key,
  });

  final int value;
  final Currency currency;
  final ValueChanged<int> onChanged;
  final bool autofocus;
  final String? label;

  @override
  Widget build(BuildContext context) => AInput(
    // With decimals, what is typed stays as typed; without, it is grouped at once.
    key: ValueKey(currency.code),
    value: value == 0 ? '' : currency.digits(value),
    same: (t) => currency.parse(t) == value && (value > 0 || t.isEmpty || t == '0'),
    onChanged: (t) => onChanged(currency.parse(t)),
    type: TextInputType.numberWithOptions(decimal: currency.decimals > 0),
    formatters: [_Grouping(currency)],
    autofocus: autofocus,
    label: label,
    hint: '0',
    style: Type.big.copyWith(fontSize: 18),
    suffix: Padding(
      padding: const EdgeInsets.only(right: 14, left: 8),
      child: Center(widthFactor: 1, child: Text(currency.symbol, style: Type.body.copyWith(color: Tone.soft))),
    ),
  );
}

class _Grouping extends TextInputFormatter {
  _Grouping(this.currency);

  final Currency currency;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue next) {
    final raw = next.text.replaceAll('.', ',');
    final cut = currency.decimals == 0 ? -1 : raw.indexOf(',');
    final whole = (cut < 0 ? raw : raw.substring(0, cut)).replaceAll(RegExp(r'\D'), '');
    if (whole.length > 12) return old;
    var text = whole.isEmpty ? '' : currency.digits(int.parse(whole) * currency.unit);
    if (cut >= 0) {
      final cents = raw.substring(cut + 1).replaceAll(RegExp(r'\D'), '');
      text = '${text.isEmpty ? '0' : text},${cents.length > currency.decimals ? cents.substring(0, currency.decimals) : cents}';
    }
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

/// How many: two large buttons, and the number itself can be typed.
class AStepper extends StatelessWidget {
  const AStepper({required this.value, required this.onChanged, required this.less, required this.more, this.min = 0, super.key});

  final num value;
  final num min;
  final ValueChanged<num> onChanged;
  final String less;
  final String more;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(border: Border.all(color: Tone.strong), borderRadius: BorderRadius.circular(6)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: less,
          constraints: const BoxConstraints.tightFor(width: 52, height: 48),
          onPressed: value > min ? () => onChanged(value - 1 < min ? min : value - 1) : null,
          icon: Icon(Icons.remove, color: value > min ? Tone.brand : Tone.strong),
        ),
        SizedBox(
          width: 64,
          child: _QtyInput(value: value, onChanged: onChanged),
        ),
        IconButton(
          tooltip: more,
          constraints: const BoxConstraints.tightFor(width: 52, height: 48),
          onPressed: () => onChanged(value + 1),
          icon: const Icon(Icons.add, color: Tone.brand),
        ),
      ],
    ),
  );
}

class _QtyInput extends StatefulWidget {
  const _QtyInput({required this.value, required this.onChanged});

  final num value;
  final ValueChanged<num> onChanged;

  @override
  State<_QtyInput> createState() => _QtyInputState();
}

class _QtyInputState extends State<_QtyInput> {
  late final _c = TextEditingController(text: formatQty(widget.value));

  num get _typed => num.tryParse(_c.text.replaceAll(',', '.')) ?? 0;

  @override
  void didUpdateWidget(_QtyInput old) {
    super.didUpdateWidget(old);
    if (_typed != widget.value) _c.text = formatQty(widget.value);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _c,
    textAlign: TextAlign.center,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,]')), LengthLimitingTextInputFormatter(7)],
    style: Type.big.copyWith(fontSize: 18),
    decoration: const InputDecoration(
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      contentPadding: EdgeInsets.symmetric(vertical: 12),
    ),
    onTap: () => _c.selection = TextSelection(baseOffset: 0, extentOffset: _c.text.length),
    onChanged: (_) => widget.onChanged(_typed),
  );
}
