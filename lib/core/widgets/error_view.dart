import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import 'icon_halo.dart';

/// Hata durumu: ikon + Türkçe mesaj + "Tekrar dene" – docs/05 §3.1 (NFR-03).
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry, this.compact = false});

  final String message;
  final VoidCallback? onRetry;

  /// Kart içinde kullanılırken daha küçük çizilir.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? AppSpacing.sm : AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconHalo(icon: Icons.error_outline, size: compact ? 56 : 104, color: scheme.error),
            SizedBox(height: compact ? AppSpacing.sm : AppSpacing.lg),
            Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            if (onRetry != null) ...[
              SizedBox(height: compact ? AppSpacing.sm : AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Tekrar dene'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
