import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_spacing.dart';
import 'app_card.dart';
import 'icon_badge.dart';

/// Tek sayı (ya da `%75` gibi kısa bir değer) gösteren kart. Kendi yüklenme ve hata durumu vardır; bir
/// kartın hatası diğerlerini etkilemez (DASH-R2).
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
  final AsyncValue<Object> value;
  final VoidCallback onRetry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: value.hasError ? onRetry : onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: value.when(
                  data: (number) => Text('$number', style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                  loading: () => const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.sm),
                      child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                  ),
                  error: (_, _) =>
                      Text('Yüklenemedi, tekrar dene', style: text.bodySmall?.copyWith(color: scheme.error)),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              IconBadge(icon, size: 36),
            ],
          ),
          Text(
            label,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Kartları iki sütuna dizer; aynı satırdakiler eşit yükseklikte olur, tek kalan kart satırı doldurur.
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
                for (final card in cards.skip(start).take(_columns)) Expanded(child: card),
              ],
            ),
          ),
      ],
    );
  }
}
