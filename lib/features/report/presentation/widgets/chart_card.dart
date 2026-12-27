import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';

/// Grafik kartlarının ortak çerçevesi: başlık, yükleniyor, hata ve "veri yok" durumları (REP-R5).
class ChartCard<T> extends StatelessWidget {
  const ChartCard({
    super.key,
    required this.title,
    required this.value,
    required this.isEmpty,
    required this.onRetry,
    required this.chart,
  });

  final String title;
  final AsyncValue<T> value;
  final bool Function(T data) isEmpty;
  final VoidCallback onRetry;
  final Widget Function(T data) chart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            Semantics(
              header: true,
              child: Text(title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            AsyncValueView<T>(
              value: value,
              onRetry: onRetry,
              compact: true,
              isEmpty: isEmpty,
              empty: const EmptyView(
                message: 'Rapor oluşturmak için yeterli veri yok.',
                icon: Icons.bar_chart_outlined,
                compact: true,
              ),
              data: chart,
            ),
          ],
        ),
      ),
    );
  }
}
