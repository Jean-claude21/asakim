import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/app/app.router.dart';
import 'package:asakim/core/ledger_service.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

class AdaptViewModel extends LedgerModel {
  AdaptViewModel(this.id) : super(locator<LedgerService>());

  final String id;
  Business get b => ledger.business(id)!;
  Setup get setup => ledger.setup(id);

  /// Sections invented by the person, switched on or not.
  List<String> get own => [
    for (final e in b.own.entries)
      if (e.value is Map && (e.value as Map)['own'] == true) e.key,
  ];

  Future<void> put(Rec r) => ledger.save([r]);
}

/// Everything a person can change without breaking a number.
class AdaptView extends StackedView<AdaptViewModel> {
  const AdaptView({required this.id, super.key});

  final String id;

  @override
  AdaptViewModel viewModelBuilder(BuildContext context) => AdaptViewModel(id);

  Future<void> _rename(BuildContext context, AdaptViewModel m) async {
    var name = m.b.name;
    var icon = m.b.icon;
    await openPanel<void>(
      context,
      title: context.t.nameAndIcon,
      children: (context) => [
        StatefulBuilder(
          builder: (context, set) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AField(context.t.name, child: AInput(value: name, onChanged: (v) => name = v)),
              _Icons(icon: icon, first: m.b.icon, onPick: (v) => set(() => icon = v)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.side),
                child: AButton(
                  context.t.save,
                  onTap: () async {
                    if (name.trim().isNotEmpty) await m.put(m.b.rec.put({'name': name.trim(), 'icon': icon}));
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _section(BuildContext context, AdaptViewModel m) async {
    var name = '';
    var icon = 'list';
    var bills = false;
    var missing = false;
    await openPanel<void>(
      context,
      title: context.t.newSection,
      children: (context) => [
        StatefulBuilder(
          builder: (context, set) {
            final t = context.t;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AField(
                  t.sectionName,
                  error: missing ? t.nameMissing : null,
                  child: AInput(value: name, hint: t.sectionNameHint, autofocus: true, onChanged: (v) => name = v),
                ),
                _Icons(icon: icon, onPick: (v) => set(() => icon = v)),
                ASwitch(title: t.sectionBills, sub: t.sectionBillsHint, on: bills, onChanged: (v) => set(() => bills = v)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.side, 14, Gap.side, 0),
                  child: AButton(
                    t.createSection,
                    onTap: () async {
                      if (name.trim().isEmpty) return set(() => missing = true);
                      await m.put(m.b.withSection(name: name.trim(), icon: icon, bills: bills));
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  @override
  Widget builder(BuildContext context, AdaptViewModel m, Widget? child) {
    final t = context.t;
    final b = m.b;
    Widget open(String title, String sub, String key) => ARow(
      title: title,
      sub: sub,
      trailing: const Icon(Icons.chevron_right, color: Tone.soft),
      onTap: () => unawaited(nav.navigateToAdaptSheetView(business: id, on: key)),
    );
    return PageBack(
      title: t.adapt,
      sub: b.name,
      children: [
        ARow(
          title: b.name,
          sub: t.nameAndIcon,
          leading: ATile(iconOf(b.icon)),
          trailing: const Icon(Icons.edit_outlined, color: Tone.brand),
          onTap: () => unawaited(_rename(context, m)),
        ),
        ASection(
          t.sections,
          top: 20,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 6),
              child: Text(t.sectionsHint, style: Type.small),
            ),
            for (final x in m.ledger.catalog.modules)
              if (!x.core)
                ASwitch(
                  title: context.own(m.setup.label(x)),
                  sub: context.own(x.hint),
                  icon: iconOf(x.icon),
                  on: b.has(x.key),
                  onChanged: (v) => unawaited(m.put(b.withModule(x.key, on: v))),
                ),
            for (final k in m.own)
              ASwitch(
                title: context.own(m.setup.type(k)?.plural),
                sub: t.yourSection,
                icon: iconOf(m.setup.type(k)?.icon ?? 'list'),
                on: b.has(k),
                onChanged: (v) => unawaited(m.put(b.withModule(k, on: v))),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.side),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ALink(t.newSection, icon: Icons.add, onTap: () => unawaited(_section(context, m))),
              ),
            ),
          ],
        ),
        ASection(
          t.fieldsAndSteps,
          children: [
            for (final s in m.setup.sheets) open(context.own(s.plural), s.stages.isEmpty ? t.fieldsOnly : t.nameFieldsSteps, s.key),
            open(t.items, t.fieldsOnly, 'item'),
            open(t.contacts, t.fieldsOnly, 'contact'),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.side, 28, Gap.side, 0),
          child: ALink(
            t.archiveBusiness,
            danger: true,
            icon: Icons.archive_outlined,
            onTap: () async {
              if (!await confirm(context, title: t.archiveAsk(b.name), body: t.archiveBody, yes: t.archive)) return;
              final u = await m.ledger.save([b.rec.put({'archived': true})]);
              if (!context.mounted) return;
              told(context, t.archived, u);
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
        ),
      ],
    );
  }
}

class _Icons extends StatelessWidget {
  const _Icons({required this.icon, required this.onPick, this.first});

  final String icon;
  final String? first;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => AField(
    context.t.icon,
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (n, i) in {?first, ...pickableIcons}.indexed)
          Semantics(
            button: true,
            selected: i == icon,
            label: '${context.t.icon} ${n + 1}',
            child: InkWell(
              onTap: () => onPick(i),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: i == icon ? Tone.brandTint : Tone.paper,
                  border: Border.all(color: i == icon ? Tone.brand : Tone.strong, width: i == icon ? 1.5 : 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(iconOf(i), color: i == icon ? Tone.brand : Tone.soft),
              ),
            ),
          ),
      ],
    ),
  );
}
