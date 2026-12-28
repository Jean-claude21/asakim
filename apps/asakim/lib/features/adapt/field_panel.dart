import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

String fieldTypeName(Texts t, FieldType f) => switch (f) {
  FieldType.text => t.ftText,
  FieldType.long => t.ftLong,
  FieldType.number => t.ftNumber,
  FieldType.money => t.ftMoney,
  FieldType.date => t.ftDate,
  FieldType.time => t.ftTime,
  FieldType.choice => t.ftChoice,
  FieldType.yesNo => t.ftYesNo,
  FieldType.contact => t.ftContact,
  _ => t.ftText,
};

/// Adds a field to a sheet, an item or a contact, or corrects one.
Future<void> editField(BuildContext context, {required String business, required String on, FieldDef? field}) async {
  final l = ledgerNow;
  final t = context.t;
  var name = field == null ? '' : context.own(field.label);
  var type = field?.type ?? FieldType.text;
  var unit = field == null ? '' : context.own(field.unit);
  var options = field?.options.map(context.own).join(', ') ?? '';
  var noName = false;
  var noOptions = false;
  await openPanel<void>(
    context,
    title: field == null ? t.addField : t.editField,
    children: (context) => [
      StatefulBuilder(
        builder: (context, set) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AField(
              t.fieldName,
              error: noName ? t.nameMissing : null,
              child: AInput(value: name, hint: t.fieldNameHint, autofocus: field == null, onChanged: (v) => name = v),
            ),
            if (field == null)
              AField(
                t.fieldKind,
                child: AChips(
                  children: [
                    for (final f in FieldType.custom)
                      // Contacts and items already are people and things.
                      if (f != FieldType.contact || (on != 'contact' && on != 'item'))
                        AChip(fieldTypeName(t, f), on: type == f, onTap: () => set(() => type = f)),
                  ],
                ),
              ),
            if (type == FieldType.number)
              AField(t.fieldUnit, child: AInput(value: unit, hint: t.fieldUnitHint, onChanged: (v) => unit = v)),
            if (type == FieldType.choice)
              AField(
                t.fieldOptions,
                error: noOptions ? t.needOptions : null,
                child: AInput(value: options, hint: t.fieldOptionsHint, onChanged: (v) => options = v),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.side),
              child: AButton(
                t.save,
                onTap: () async {
                  final list = options.split(RegExp('[,;\n]')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
                  noName = name.trim().isEmpty;
                  noOptions = type == FieldType.choice && list.length < 2;
                  if (noName || noOptions) return set(() {});
                  await l.save([
                    l.business(business)!.withField(on, {
                      'key': field?.key ?? 'f_${newId().substring(0, 8)}',
                      'type': type.name,
                      'label': name.trim(),
                      if (type == FieldType.number && unit.trim().isNotEmpty) 'unit': unit.trim(),
                      if (type == FieldType.choice) 'options': list,
                    }),
                  ]);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ),
            if (field != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.side, 8, Gap.side, 0),
                child: ALink(
                  t.removeField,
                  danger: true,
                  icon: Icons.delete_outline,
                  onTap: () async {
                    final u = await l.save([l.business(business)!.withoutField(on, field.key)]);
                    if (!context.mounted) return;
                    told(context, t.fieldRemoved, u);
                    Navigator.pop(context);
                  },
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
