import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// Which items, how many of each.
class ItemsField extends StatelessWidget {
  const ItemsField({
    required this.items,
    required this.lines,
    required this.onChanged,
    required this.price,
    this.fresh,
    this.freshQty = 1,
    this.onFresh,
    this.many = true,
    this.quantities = true,
    this.hint,
    super.key,
  });

  final List<Item> items;
  final List<Line> lines;
  final ValueChanged<List<Line>> onChanged;

  /// The usual amount of one.
  final int Function(Item) price;

  /// A name not in the list yet, when [onFresh] allows it.
  final String? fresh;
  final num freshQty;
  final void Function(String? name, num qty)? onFresh;
  final bool many;
  final bool quantities;
  final String? hint;

  void _toggle(Item i) {
    final has = lines.any((l) => l.item == i.rec.id);
    final line = Line(item: i.rec.id, amount: price(i));
    onChanged(
      has
          ? lines.where((l) => l.item != i.rec.id).toList()
          : many
          ? [...lines, line]
          : [line],
    );
  }

  void _qty(Line l, num q) {
    final i = items.where((i) => i.rec.id == l.item).firstOrNull;
    final each = l.qty > 0 ? l.amount / l.qty : (i == null ? 0 : price(i));
    onChanged([
      for (final x in lines) x.item == l.item ? Line(item: l.item, qty: q, amount: (each * q).round()) : x,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final typing = fresh != null;
    Widget count(String name, num q, ValueChanged<num> f) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 6,
        children: [
          ConstrainedBox(constraints: const BoxConstraints(minWidth: 120, maxWidth: 240), child: Text(name, style: Type.body)),
          AStepper(value: q, less: t.less, more: t.more, onChanged: f),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (items.isNotEmpty)
          AChips(
            children: [
              for (final i in items) AChip(i.name, on: lines.any((l) => l.item == i.rec.id), onTap: () => _toggle(i)),
              if (onFresh != null)
                AChip(t.otherItem, icon: Icons.add, on: typing, onTap: () => onFresh!(typing ? null : '', freshQty)),
            ],
          ),
        if (onFresh != null && (typing || items.isEmpty))
          Padding(
            padding: EdgeInsets.only(top: items.isEmpty ? 0 : 10),
            child: AInput(value: fresh ?? '', label: t.itemName, hint: hint ?? t.itemName, onChanged: (v) => onFresh!(v, freshQty)),
          ),
        if (quantities) ...[
          for (final l in lines)
            if (items.where((i) => i.rec.id == l.item).firstOrNull case final Item i)
              count(i.unit.isEmpty ? i.name : '${i.name} (${i.unit})', l.qty, (q) => _qty(l, q)),
          if (lines.isEmpty && (fresh ?? '').trim().isNotEmpty) count(fresh!, freshQty, (q) => onFresh!(fresh, q)),
        ],
      ],
    );
  }
}
