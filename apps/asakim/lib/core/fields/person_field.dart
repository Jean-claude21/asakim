import 'package:asakim/core/ui.dart';
import 'package:asakim_engine/asakim_engine.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// Someone known, or a new name. One field does both.
class PersonField extends StatefulWidget {
  const PersonField({
    required this.contact,
    required this.fresh,
    required this.onChanged,
    this.business,
    this.supplier = false,
    this.first = const [],
    super.key,
  });

  final String? contact;
  final String? fresh;
  final void Function(String? id, String? name) onChanged;
  final String? business;
  final bool supplier;

  /// Contacts to propose before the others, such as those who owe money.
  final List<String> first;

  @override
  State<PersonField> createState() => _PersonFieldState();
}

class _PersonFieldState extends State<PersonField> {
  @override
  Widget build(BuildContext context) {
    final l = ledgerNow;
    final chosen = l.contact(widget.contact);
    final typed = widget.fresh ?? '';
    final said = plain(typed);
    final all = l.contacts(business: widget.business);
    int rank(Contact c) {
      final i = widget.first.indexOf(c.rec.id);
      if (i >= 0) return i;
      return 1000 + (c.supplier == widget.supplier ? 0 : 1);
    }

    final near = [
      for (final c in all)
        if (said.isEmpty || plain(c.name).contains(said)) c,
    ]..sort((a, b) => rank(a).compareTo(rank(b)));
    final exact = all.where((c) => plain(c.name) == said).firstOrNull;
    if (chosen != null) {
      return AChips(
        children: [
          AChip(chosen.name, on: true, icon: Icons.person_outline, onTap: () => widget.onChanged(null, null)),
          ALink(context.t.change, onTap: () => widget.onChanged(null, null)),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AInput(
          value: typed,
          hint: widget.supplier ? context.t.supplierName : context.t.personName,
          onChanged: (v) => widget.onChanged(null, v.trim().isEmpty ? null : v),
          onDone: () {
            if (exact != null) widget.onChanged(exact.rec.id, null);
          },
        ),
        if (near.isNotEmpty) ...[
          const SizedBox(height: 8),
          AChips(
            children: [
              for (final c in near.take(5)) AChip(c.name, on: false, onTap: () => widget.onChanged(c.rec.id, null)),
            ],
          ),
        ],
      ],
    );
  }
}
