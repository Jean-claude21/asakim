import 'package:asakim/core/fields/items_field.dart';
import 'package:asakim/core/fields/person_field.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// The control of any field, from the catalog or invented by the person.
class FieldEditor extends StatelessWidget {
  const FieldEditor({
    required this.field,
    required this.value,
    required this.onChanged,
    this.business,
    this.fresh,
    this.onFresh,
    this.error,
    super.key,
  });

  final FieldDef field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final String? business;

  /// For a contact who is not in the ledger yet.
  final String? fresh;
  final ValueChanged<String?>? onFresh;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final l = ledgerNow;
    final label = context.own(field.label);
    if (field.type == FieldType.yesNo) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: ASwitch(title: label, on: value == true, onChanged: onChanged),
      );
    }
    return AField(
      field.unit == null ? label : '$label (${context.own(field.unit)})',
      error: error,
      child: switch (field.type) {
        FieldType.text => AInput(value: value as String? ?? '', onChanged: onChanged),
        FieldType.long => AInput(value: value as String? ?? '', onChanged: onChanged, lines: 4),
        FieldType.number => AInput(
          value: value is num ? formatQty(value! as num) : '',
          type: const TextInputType.numberWithOptions(decimal: true),
          same: (s) => num.tryParse(s.replaceAll(',', '.')) == value,
          onChanged: (v) => onChanged(num.tryParse(v.replaceAll(',', '.'))),
        ),
        FieldType.money => AMoneyInput(
          value: value is num ? (value! as num).round() : 0,
          currency: l.currencyOf(l.spaceOf(business)),
          onChanged: onChanged,
        ),
        FieldType.date => DayField(value: value as String?, quick: const [0, 1, 7], onChanged: onChanged),
        FieldType.time => AChips(
          children: [
            AChip(
              value as String? ?? t.pickTime,
              icon: Icons.schedule,
              on: value != null,
              onTap: () async {
                final p = (value as String?)?.split(':').map(int.parse).toList();
                final v = await showTimePicker(
                  context: context,
                  initialTime: p == null ? const TimeOfDay(hour: 9, minute: 0) : TimeOfDay(hour: p[0], minute: p[1]),
                );
                if (v != null) onChanged('${v.hour.toString().padLeft(2, '0')}:${v.minute.toString().padLeft(2, '0')}');
              },
            ),
          ],
        ),
        FieldType.choice => AChips(
          children: [
            for (final o in field.options)
              AChip(context.own(o), on: _same(o), onTap: () => onChanged(_same(o) ? null : o)),
          ],
        ),
        FieldType.contact => PersonField(
          contact: value as String?,
          fresh: fresh,
          business: business,
          onChanged: (id, name) {
            onChanged(id);
            onFresh?.call(name);
          },
        ),
        FieldType.items => ItemsField(
          items: business == null ? const [] : l.items(business!).where((i) => i.nature != 'material').toList(),
          lines: linesOf(value),
          price: (i) => i.price,
          onChanged: (v) => onChanged(v.isEmpty ? null : [for (final x in v) x.toJson()]),
        ),
        FieldType.sheet => _links(context),
        FieldType.member => _member(context),
        FieldType.yesNo => const SizedBox.shrink(),
      },
    );
  }

  bool _same(Object? o) => o is Map ? (value is Map && (value! as Map)['fr'] == o['fr']) : value == o;

  Widget _links(BuildContext context) {
    final list = ledgerNow.sheets(business: business, type: field.to).where((s) => s.closed == null || s.rec.id == value).take(8).toList();
    if (list.isEmpty) return Text(context.t.nothingToLink, style: Type.small);
    return AChips(
      children: [
        for (final s in list) AChip(s.title, on: s.rec.id == value, onTap: () => onChanged(value == s.rec.id ? null : s.rec.id)),
      ],
    );
  }

  Widget _member(BuildContext context) {
    final names = <String>{
      if (ledgerNow.personName.isNotEmpty) ledgerNow.personName,
      for (final s in ledgerNow.sheets(business: business))
        if (s.fields[field.key] is String) s.fields[field.key]! as String,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AInput(value: value as String? ?? '', hint: context.t.personName, onChanged: onChanged),
        if (names.isNotEmpty) ...[
          const SizedBox(height: 8),
          AChips(
            children: [
              for (final n in names.take(5)) AChip(n, on: value == n, onTap: () => onChanged(value == n ? null : n)),
            ],
          ),
        ],
      ],
    );
  }
}

/// How a filled field reads.
String? fieldText(BuildContext context, FieldDef f, Object? v, String space) {
  if (v == null || v == '' || v == false || v == 0) return null;
  final l = ledgerNow;
  return switch (f.type) {
    FieldType.money => l.money((v as num).round(), space),
    FieldType.number => '${formatQty(v as num)}${f.unit == null ? '' : ' ${context.own(f.unit)}'}',
    FieldType.date => context.day(v as String),
    FieldType.yesNo => context.t.yes,
    FieldType.choice => context.own(v),
    FieldType.contact => l.contact(v as String)?.name,
    FieldType.items => [
      for (final x in linesOf(v))
        if (l.item(x.item) case final Item i) '${formatQty(x.qty)} ${i.name}',
    ].join(', '),
    FieldType.sheet => l.notebook.find(v as String) == null ? null : Sheet(l.notebook.find(v)!).title,
    _ => v.toString(),
  };
}

class FieldValues extends StatelessWidget {
  const FieldValues({required this.fields, required this.values, required this.space, super.key});

  final List<FieldDef> fields;
  final Map<String, dynamic> values;
  final String space;

  @override
  Widget build(BuildContext context) => ASums(
    lines: [
      for (final f in fields)
        if (fieldText(context, f, values[f.key], space) case final String s) (context.own(f.label), s),
    ],
  );
}
