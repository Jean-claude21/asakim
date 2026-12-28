import 'dart:async';

import 'package:asakim/app/app.locator.dart';
import 'package:asakim/core/device.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim/features/sheets/field_editor.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// Adds or corrects something that is sold, bought or rented.
Future<void> editItem(BuildContext context, {required String business, Item? item}) async {
  final l = ledgerNow;
  final b = l.business(business)!;
  final trade = l.catalog.trade(b.trade);
  final cur = l.currencyOf(l.spaceOf(business));
  final extra = l.setup(business).extra('item');
  var name = item?.name ?? '';
  var price = item?.price ?? 0;
  var cost = item?.cost ?? 0;
  var opening = item?.opening ?? 0;
  var low = item?.low ?? 0;
  var unit = item?.unit ?? '';
  var nature = item?.nature ?? trade.nature;
  var photo = item?.rec.data['photo'] as String?;
  final values = {...?(item?.rec.data['fields'] as Map?)?.cast<String, dynamic>()};
  var missing = false;
  var details = false;
  await openPanel<void>(
    context,
    title: item == null ? context.t.newItem : context.t.edit,
    children: (context) => [
      StatefulBuilder(
        builder: (context, set) {
          final t = context.t;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AField(
                t.itemName,
                error: missing ? t.nameMissing : null,
                child: AInput(value: name, hint: context.own(trade.itemExample), autofocus: item == null, onChanged: (v) => name = v),
              ),
              AField(
                t.itemNature,
                child: AChips(
                  children: [
                    AChip(t.natureProduct, on: nature == 'product', onTap: () => set(() => nature = 'product')),
                    AChip(t.natureService, on: nature == 'service', onTap: () => set(() => nature = 'service')),
                    if (b.has('making')) AChip(t.natureMaterial, on: nature == 'material', onTap: () => set(() => nature = 'material')),
                  ],
                ),
              ),
              if (nature != 'material')
                AField(t.sellPrice, child: AMoneyInput(value: price, currency: cur, onChanged: (v) => price = v)),
              AField(
                nature == 'service' ? t.costService : t.costUnit,
                hint: t.costHint,
                child: AMoneyInput(value: cost, currency: cur, onChanged: (v) => cost = v),
              ),
              if (nature != 'service')
                AField(
                  item == null ? t.howManyNow : t.howManyStart,
                  hint: item == null ? null : t.howManyStartHint,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AStepper(value: opening, less: t.less, more: t.more, onChanged: (v) => set(() => opening = v)),
                  ),
                ),
              for (final f in extra) FieldEditor(field: f, value: values[f.key], business: business, onChanged: (v) => set(() => values[f.key] = v)),
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 8),
                child: ALink(
                  details ? t.lessDetails : t.moreDetails,
                  icon: details ? Icons.expand_less : Icons.expand_more,
                  onTap: () => set(() => details = !details),
                ),
              ),
              if (details) ...[
                if (nature != 'service') ...[
                  AField(t.unit, child: AInput(value: unit, hint: t.unitHint, onChanged: (v) => unit = v)),
                  AField(
                    t.warnUnder,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AStepper(value: low, less: t.less, more: t.more, onChanged: (v) => set(() => low = v)),
                    ),
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.side, 0, Gap.side, 16),
                  child: Row(
                    children: [
                      if (photo != null) ...[ATile(Icons.image_outlined, image: pictureOf(photo)), const SizedBox(width: 14)],
                      ALink(
                        photo == null ? t.addPhoto : t.removePhoto,
                        icon: photo == null ? Icons.photo_camera_outlined : Icons.close,
                        onTap: () async {
                          if (photo != null) return set(() => photo = null);
                          final p = await locator<Device>().picture(camera: true);
                          if (p != null) set(() => photo = p);
                        },
                      ),
                    ],
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Gap.side),
                child: AButton(
                  t.save,
                  onTap: () async {
                    if (name.trim().isEmpty) return set(() => missing = true);
                    final rec = item?.rec ?? l.clerk(business).item(business, name);
                    await l.save([
                      rec.put({
                        'name': name.trim(),
                        'price': price == 0 || nature == 'material' ? null : price,
                        'cost': cost == 0 ? null : cost,
                        'opening': opening == 0 || nature == 'service' ? null : opening,
                        'low': low == 0 ? null : low,
                        'unit': unit.trim().isEmpty ? null : unit.trim(),
                        'nature': nature,
                        'photo': photo,
                        'fields': values.isEmpty ? null : values,
                      }),
                    ]);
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
