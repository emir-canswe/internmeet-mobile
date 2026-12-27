import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';

/// Tek sayı gösteren kart. Kendi yüklenme ve hata durumu vardır; bir kartın hatası diğerlerini
/// etkilemez (DASH-R2).
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.onRetry,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final AsyncValue<int> value;
  final VoidCallback onRetry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: value.hasError ? onRetry : onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Icon(icon, color: scheme.primary),
              value.when(
                data: (number) => Text(
                  '$number',
                  style: text.headlineMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
                ),
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                error: (_, _) =>
                    Text('Yüklenemedi, tekrar dene', style: text.bodySmall?.copyWith(color: scheme.error)),
              ),
              Text(label, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartları iki sütuna dizer; aynı satırdakiler eşit yükseklikte olur.
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.cards});

  final List<Widget> cards;

  static const _columns = 2;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.md,
      children: [
        for (var start = 0; start < cards.length; start += _columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                for (var i = start; i < start + _columns; i++)
                  Expanded(child: i < cards.length ? cards[i] : const SizedBox.shrink()),
              ],
            ),
          ),
      ],
    );
  }
}
