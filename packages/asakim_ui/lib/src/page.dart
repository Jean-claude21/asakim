import 'package:asakim_ui/src/controls.dart';
import 'package:asakim_ui/src/theme.dart';
import 'package:flutter/material.dart';

/// Every page has the same shape: a title, what follows, and one action at the bottom.
class APage extends StatelessWidget {
  const APage({
    required this.title,
    required this.children,
    this.sub,
    this.back,
    this.backLabel = '',
    this.actions = const [],
    this.bottom,
    this.banner,
    this.brand,
    super.key,
  });

  final String title;

  /// The logo, on a line of its own above the title, for the entry screens.
  final Widget? brand;
  final String? sub;
  final VoidCallback? back;
  final String backLabel;
  final List<Widget> actions;
  final List<Widget> children;

  /// The main action, always in reach of the thumb.
  final Widget? bottom;
  final Widget? banner;

  @override
  Widget build(BuildContext context) => Material(
    color: Tone.paper,
    child: SafeArea(
      child: Column(
        children: [
          ?banner,
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(top: 12, bottom: 32),
                  children: [
                    if (brand != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(Gap.side, 4, 8, 14),
                        child: Row(
                          children: [
                            Expanded(child: Align(alignment: Alignment.centerLeft, child: brand)),
                            ...actions,
                          ],
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(back == null ? Gap.side : 8, 4, brand == null ? 8 : Gap.side, 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (back != null)
                            IconButton(
                              tooltip: backLabel,
                              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
                              onPressed: back,
                              icon: const Icon(Icons.arrow_back, color: Tone.text),
                            ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 7),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Semantics(header: true, child: Text(title, style: Type.title)),
                                  if (sub != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(sub!, style: Type.small)),
                                ],
                              ),
                            ),
                          ),
                          if (brand == null) ...actions,
                        ],
                      ),
                    ),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
          if (bottom != null) ABottom(child: bottom!),
        ],
      ),
    ),
  );
}

/// The one action of a page, always under the thumb.
class ABottom extends StatelessWidget {
  const ABottom({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Tone.paper,
      border: Border(top: BorderSide(color: Tone.hairline)),
    ),
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Padding(padding: const EdgeInsets.fromLTRB(Gap.side, 12, Gap.side, 12), child: child),
      ),
    ),
  );
}

/// A part of a page: a heading, sometimes a short action, then its content.
class ASection extends StatelessWidget {
  const ASection(this.title, {required this.children, this.action, this.top = Gap.section, super.key});

  final String title;
  final Widget? action;
  final List<Widget> children;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.side),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Row(
              children: [
                Expanded(child: Semantics(header: true, child: Text(title, style: Type.heading))),
                if (action case final ALink a) a.atEnd else ?action,
              ],
            ),
          ),
        ),
        ...children,
      ],
    ),
  );
}

/// The bottom bar.
class ATabs extends StatelessWidget {
  const ATabs({required this.items, required this.at, required this.onTap, this.main, super.key});

  final List<(IconData, String)> items;

  /// The action everyone comes for, in the middle.
  final (IconData, String, VoidCallback)? main;
  final int at;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(color: Tone.paper, border: Border(top: BorderSide(color: Tone.hairline))),
    child: SafeArea(
      top: false,
      child: Row(
        children: [
          for (final (i, item) in items.indexed) ...[
            if (main != null && i == items.length ~/ 2) Expanded(child: _main(context, main!)),
            Expanded(child: _tab(context, i, item)),
          ],
        ],
      ),
    ),
  );
}

extension on ATabs {
  Widget _label(BuildContext context, String text, {required bool on}) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
    style: Type.small.copyWith(
      fontSize: 12,
      color: on ? Tone.brand : Tone.soft,
      fontWeight: on ? FontWeight.w700 : FontWeight.w500,
    ),
  );

  Widget _tab(BuildContext context, int i, (IconData, String) item) => Semantics(
    button: true,
    selected: i == at,
    child: InkWell(
      onTap: () => onTap(i),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.$1, color: i == at ? Tone.brand : Tone.soft),
            const SizedBox(height: 3),
            _label(context, item.$2, on: i == at),
          ],
        ),
      ),
    ),
  );

  Widget _main(BuildContext context, (IconData, String, VoidCallback) m) => Semantics(
    button: true,
    child: InkWell(
      onTap: m.$3,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(2, 7, 2, 11),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 28,
              decoration: BoxDecoration(color: Tone.brand, borderRadius: BorderRadius.circular(8)),
              child: Icon(m.$1, color: Tone.paper, size: 22),
            ),
            const SizedBox(height: 3),
            _label(context, m.$2, on: true),
          ],
        ),
      ),
    ),
  );
}

/// A choice or a small form over the page.
Future<T?> openPanel<T>(BuildContext context, {required String title, required List<Widget> Function(BuildContext) children}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(top: 22, bottom: 20),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 14),
              child: Semantics(header: true, child: Text(title, style: Type.heading)),
            ),
            ...children(context),
          ],
        ),
      ),
    );
