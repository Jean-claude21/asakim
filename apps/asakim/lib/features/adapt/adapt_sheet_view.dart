import 'dart:async';

import 'package:asakim/core/ui.dart';
import 'package:asakim/features/adapt/adapt_view.dart';
import 'package:asakim/features/adapt/field_panel.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

/// The words, fields and stages of one section, of items or of contacts.
class AdaptSheetView extends StackedView<AdaptViewModel> {
  const AdaptSheetView({required this.business, required this.on, super.key});

  final String business;
  final String on;

  @override
  AdaptViewModel viewModelBuilder(BuildContext context) => AdaptViewModel(business);

  Future<void> _names(BuildContext context, AdaptViewModel m, SheetType s) async {
    var one = context.own(s.label);
    var many = context.own(s.plural);
    await openPanel<void>(
      context,
      title: context.t.itsName,
      children: (context) => [
        AField(context.t.nameOne, child: AInput(value: one, onChanged: (v) => one = v)),
        AField(context.t.nameMany, child: AInput(value: many, onChanged: (v) => many = v)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.side),
          child: AButton(
            context.t.save,
            onTap: () async {
              if (one.trim().isNotEmpty && many.trim().isNotEmpty) await m.put(m.b.withName(on, label: one.trim(), plural: many.trim()));
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ),
      ],
    );
  }

  Future<void> _stage(BuildContext context, AdaptViewModel m, SheetType s, [StageDef? stage]) async {
    var name = stage == null ? '' : context.own(stage.label);
    final all = s.stages.map((x) => x.json).toList();
    final at = stage == null ? -1 : all.indexWhere((x) => x['key'] == stage.key);
    final used = stage != null && m.ledger.sheets(business: business, type: on, open: true).any((x) => x.stage == stage.key);
    Future<void> put(BuildContext context, List<Json> stages) async {
      await m.put(m.b.withStages(on, stages));
      if (context.mounted) Navigator.pop(context);
    }

    await openPanel<void>(
      context,
      title: stage == null ? context.t.addStage : context.t.editStage,
      children: (context) => [
        AField(context.t.stageName, child: AInput(value: name, hint: context.t.stageNameHint, autofocus: stage == null, onChanged: (v) => name = v)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.side),
          child: AButton(
            context.t.save,
            onTap: () async {
              if (name.trim().isEmpty) return;
              if (at >= 0) {
                // The person's word also becomes the button that leads there.
                final next = {...all[at], 'label': name.trim()}..remove('action');
                return put(context, [...all]..[at] = next);
              }
              // A new stage goes just before the end.
              final end = all.indexWhere((x) => x['end'] != null);
              await put(context, [...all]..insert(end < 0 ? all.length : end, {'key': 's_${newId().substring(0, 8)}', 'label': name.trim()}));
            },
          ),
        ),
        if (stage != null && stage.end == null && all.where((x) => x['end'] == null).length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.side, 8, Gap.side, 0),
            child: Wrap(
              spacing: 24,
              children: [
                if (at > 0)
                  ALink(context.t.moveUp, icon: Icons.arrow_upward, onTap: () {
                    final l = [...all];
                    l.insert(at - 1, l.removeAt(at));
                    unawaited(put(context, l));
                  }),
                if (!used) ALink(context.t.delete, danger: true, icon: Icons.delete_outline, onTap: () => unawaited(put(context, [...all]..removeAt(at)))),
                if (used) Padding(padding: const EdgeInsets.only(top: 12), child: Text(context.t.stageUsed, style: Type.small)),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget builder(BuildContext context, AdaptViewModel m, Widget? child) {
    final t = context.t;
    final s = m.setup.type(on);
    final fields = s?.fields ?? m.setup.extra(on);
    final hidden = s == null ? const <FieldDef>[] : m.setup.hiddenFields(on);
    // The engine needs these: their name can change, not their presence.
    bool fixed(FieldDef f) => f.required || f.key == 'amount' || (s?.holds ?? false) && f.key == 'lines';
    return PageBack(
      title: s == null ? (on == 'item' ? t.items : t.contacts) : context.own(s.plural),
      sub: m.b.name,
      bottom: AButton(t.addField, icon: Icons.add, onTap: () => unawaited(editField(context, business: business, on: on))),
      children: [
        if (s != null)
          ARow(
            title: context.own(s.label),
            sub: t.itsName,
            trailing: const Icon(Icons.edit_outlined, color: Tone.brand),
            onTap: () => unawaited(_names(context, m, s)),
          ),
        ASection(
          t.fields,
          top: s == null ? 0 : 20,
          children: [
            if (fields.isEmpty) AEmpty(t.fieldsEmpty),
            for (final f in fields)
              ARow(
                title: context.own(f.label),
                sub: f.own ? fieldTypeName(t, f.type) : (fixed(f) ? t.alwaysThere : (f.more ? t.underDetails : null)),
                strong: false,
                trailing: f.own
                    ? const Icon(Icons.edit_outlined, color: Tone.brand)
                    : fixed(f)
                    ? null
                    : ALink(t.hide, onTap: () => unawaited(m.put(m.b.withHidden(on, f.key, hidden: true)))),
                onTap: f.own ? () => unawaited(editField(context, business: business, on: on, field: f)) : null,
              ),
            for (final f in hidden)
              ARow(
                title: context.own(f.label),
                sub: t.hidden,
                strong: false,
                titleColor: Tone.soft,
                trailing: ALink(t.show, onTap: () => unawaited(m.put(m.b.withHidden(on, f.key, hidden: false)))),
              ),
          ],
        ),
        if (s != null && s.stages.isNotEmpty)
          ASection(
            t.stages,
            action: ALink(t.add, icon: Icons.add, onTap: () => unawaited(_stage(context, m, s))),
            children: [
              for (final (i, x) in s.stages.indexed)
                ARow(
                  title: x.end == null ? '${i + 1}. ${context.own(x.label)}' : context.own(x.label),
                  sub: x.end == 'done' ? t.stageEnd : (x.end == 'cancel' ? t.stageCancel : null),
                  strong: false,
                  trailing: const Icon(Icons.edit_outlined, color: Tone.brand),
                  onTap: () => unawaited(_stage(context, m, s, x)),
                ),
            ],
          ),
      ],
    );
  }
}
