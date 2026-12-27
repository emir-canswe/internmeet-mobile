import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import 'icon_halo.dart';

/// Boş durum: ikon + açıklama + opsiyonel aksiyon – docs/05 §3.1 (NFR-03).
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Kart içinde kullanılırken daha küçük çizilir.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? AppSpacing.sm : AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconHalo(icon: icon, size: compact ? 56 : 104),
            SizedBox(height: compact ? AppSpacing.sm : AppSpacing.lg),
            Text(
              message,
              textAlign: TextAlign.center,
              style: (compact ? text.bodyMedium : text.bodyLarge)?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: compact ? AppSpacing.sm : AppSpacing.lg),
              FilledButton.tonal(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
