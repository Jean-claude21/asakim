import 'package:asakim/core/ui.dart';
import 'package:asakim_ui/asakim_ui.dart';
import 'package:flutter/material.dart';

/// Where the money goes or comes from.
class BoxField extends StatelessWidget {
  const BoxField({required this.value, required this.onChanged, this.business, super.key});

  final String? value;
  final ValueChanged<String> onChanged;
  final String? business;

  @override
  Widget build(BuildContext context) => AChips(
    children: [
      for (final b in ledgerNow.boxes(business))
        AChip(b.name, icon: iconOf(b.icon), on: b.rec.id == value, onTap: () => onChanged(b.rec.id)),
    ],
  );
}
