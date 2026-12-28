import 'package:asakim_ui/src/theme.dart';
import 'package:flutter/material.dart';

/// A line of a list: what, a detail, a value.
class ARow extends StatelessWidget {
  const ARow({
    required this.title,
    this.sub,
    this.leading,
    this.value,
    this.valueSub,
    this.valueColor,
    this.trailing,
    this.onTap,
    this.strong = true,
    this.titleColor,
    super.key,
  });

  final String title;
  final String? sub;
  final Widget? leading;
  final String? value;
  final String? valueSub;
  final Color? valueColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool strong;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    // With large text, the value goes under the title rather than squeezing it.
    final large = MediaQuery.textScalerOf(context).scale(15) > 20;
    final amount = value == null && valueSub == null
        ? null
        : Column(
            crossAxisAlignment: large ? CrossAxisAlignment.start : CrossAxisAlignment.end,
            children: [
              if (value != null) Text(value!, style: Type.amount.copyWith(color: valueColor)),
              if (valueSub != null) Text(valueSub!, style: Type.small),
            ],
          );
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.side, vertical: 10),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 14)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: (strong ? Type.strong : Type.body).copyWith(color: titleColor)),
                      if (sub != null && sub!.isNotEmpty) Text(sub!, style: Type.small),
                      if (large) ?amount,
                    ],
                  ),
                ),
                if (amount != null && !large) ...[const SizedBox(width: 12), amount],
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The square that carries the icon of a business or an item.
class ATile extends StatelessWidget {
  const ATile(this.icon, {this.size = 48, this.image, super.key});

  final IconData icon;
  final double size;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: Tone.muted, borderRadius: BorderRadius.circular(8)),
    child: image == null
        ? Icon(icon, size: size * .5, color: Tone.brand)
        : Image(image: image!, fit: BoxFit.cover, gaplessPlayback: true),
  );
}

/// The first letter of a person.
class AFace extends StatelessWidget {
  const AFace(this.name, {this.size = 44, super.key});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: Tone.brandTint, shape: BoxShape.circle),
      child: Text(
        name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase(),
        style: Type.strong.copyWith(color: Tone.brand, fontSize: size * .38),
        textScaler: TextScaler.noScaling,
      ),
    ),
  );
}

/// Lines of an addition, with its total.
class ASums extends StatelessWidget {
  const ASums({required this.lines, this.total, this.totalColor, super.key});

  final List<(String, String)> lines;
  final (String, String)? total;
  final Color? totalColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Gap.side),
    child: Column(
      children: [
        for (final (a, b) in lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(a, style: Type.body.copyWith(color: Tone.soft))),
                const SizedBox(width: 12),
                Flexible(child: Text(b, style: Type.amount, textAlign: TextAlign.right)),
              ],
            ),
          ),
        if (total != null) ...[
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
          Row(
            children: [
              Expanded(child: Text(total!.$1, style: Type.strong)),
              const SizedBox(width: 12),
              Text(total!.$2, style: Type.big.copyWith(color: totalColor)),
            ],
          ),
        ],
      ],
    ),
  );
}

/// The only coloured block: something that deserves attention, with what to do about it.
class ANotice extends StatelessWidget {
  const ANotice({required this.title, this.body, this.actions = const [], this.calm = false, super.key});

  final String title;
  final String? body;
  final List<Widget> actions;

  /// An answer, not a warning.
  final bool calm;
  Color get _ink => calm ? Tone.text : Tone.onNotice;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: Gap.side),
    padding: EdgeInsets.fromLTRB(16, 14, 16, actions.isEmpty ? 14 : 2),
    decoration: BoxDecoration(color: calm ? Tone.brandTint : Tone.notice, borderRadius: BorderRadius.circular(8)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Type.strong.copyWith(color: _ink)),
        if (body != null) Text(body!, style: Type.body.copyWith(color: _ink)),
        if (actions.isNotEmpty) Wrap(spacing: 24, children: actions),
      ],
    ),
  );
}

/// What to do when there is nothing yet.
class AEmpty extends StatelessWidget {
  const AEmpty(this.text, {this.action, super.key});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Gap.side, vertical: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: Type.body.copyWith(color: Tone.soft)),
        if (action != null) Padding(padding: const EdgeInsets.only(top: 14), child: action),
      ],
    ),
  );
}

/// How far a piece of work is.
class ASteps extends StatelessWidget {
  const ASteps({required this.count, required this.at, required this.label, super.key});

  final int count;
  final int at;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 4,
              decoration: BoxDecoration(
                color: i <= at ? Tone.brand : Tone.hairline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

/// A line with a switch.
class ASwitch extends StatelessWidget {
  const ASwitch({required this.title, required this.on, required this.onChanged, this.sub, this.icon, super.key});

  final String title;
  final String? sub;
  final IconData? icon;
  final bool on;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: ARow(
      title: title,
      sub: sub,
      leading: icon == null ? null : Icon(icon, color: on ? Tone.brand : Tone.soft),
      onTap: onChanged == null ? null : () => onChanged!(!on),
      trailing: Switch(
        value: on,
        onChanged: onChanged,
        activeTrackColor: Tone.brand,
        inactiveTrackColor: Tone.muted,
        inactiveThumbColor: Tone.soft,
        trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Tone.brand : Tone.strong),
      ),
    ),
  );
}
