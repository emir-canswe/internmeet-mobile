import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// Arama kutusu + filtre butonu (aktif filtre sayısı rozetli) – docs/05 §3.
class SearchFilterBar extends StatelessWidget {
  const SearchFilterBar({
    super.key,
    required this.onSearch,
    this.onFilterTap,
    this.activeFilterCount = 0,
    this.hint = 'Ara...',
    this.controller,
  });

  final ValueChanged<String> onSearch;
  final VoidCallback? onFilterTap;
  final int activeFilterCount;
  final String hint;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            textInputAction: TextInputAction.search,
            onSubmitted: onSearch,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: const Icon(Icons.search),
              fillColor: Theme.of(context).cardTheme.color,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              isDense: true,
            ),
          ),
        ),
        if (onFilterTap != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Badge(
            isLabelVisible: activeFilterCount > 0,
            label: Text('$activeFilterCount'),
            child: IconButton.filled(
              style: IconButton.styleFrom(
                fixedSize: const Size.square(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.controlRadius)),
              ),
              tooltip: 'Filtrele',
              onPressed: onFilterTap,
              icon: const Icon(Icons.tune),
            ),
          ),
        ],
      ],
    );
  }
}
