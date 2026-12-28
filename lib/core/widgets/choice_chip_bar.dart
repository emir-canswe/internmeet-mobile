import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// Yana kaydırılan tek seçimli filtre satırı; ilk seçenek "Tümü" ([selected] null).
class ChoiceChipBar<T extends Object> extends StatelessWidget {
  const ChoiceChipBar({
    super.key,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
  });

  final List<T> values;
  final String Function(T value) labelOf;
  final T? selected;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen, vertical: AppSpacing.sm),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          for (final value in [null, ...values])
            ChoiceChip(
              label: Text(value == null ? 'Tümü' : labelOf(value)),
              selected: value == selected,
              onSelected: (_) => onSelected(value),
            ),
        ],
      ),
    );
  }
}
