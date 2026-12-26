import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// Salt okunur bilgi satırı: solda etiket, sağda değer.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: style?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 3, child: Text(value, style: style?.copyWith(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
