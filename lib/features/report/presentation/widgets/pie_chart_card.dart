import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/chart_item.dart';
import 'chart_card.dart';

/// Dağılımı gösteren halka grafik. Her dilimin adı, sayısı ve yüzdesi altında yazar; bilgi yalnızca
/// renge bağlı kalmaz.
class PieChartCard extends StatelessWidget {
  const PieChartCard({
    super.key,
    required this.title,
    required this.items,
    required this.colorOf,
    required this.onRetry,
  });

  final String title;
  final AsyncValue<List<ChartItem>> items;

  /// Dilimin rengi; [index] listedeki sırasıdır.
  final Color Function(int index, ChartItem item) colorOf;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ChartCard<List<ChartItem>>(
      title: title,
      value: items,
      isEmpty: (items) => items.isEmpty,
      onRetry: onRetry,
      chart: (items) {
        final total = items.fold(0, (sum, item) => sum + item.value);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            // Aynı bilgi alttaki listede okunduğu için ekran okuyucu çizimi atlar.
            ExcludeSemantics(
              child: SizedBox(
                height: 180,
                child: PieChart(PieChartData(
                  sectionsSpace: items.length == 1 ? 0 : 2,
                  centerSpaceRadius: 52,
                  startDegreeOffset: -90,
                  sections: [
                    for (final (index, item) in items.indexed)
                      PieChartSectionData(
                        value: item.value.toDouble(),
                        color: colorOf(index, item),
                        radius: 34,
                        showTitle: false,
                      ),
                  ],
                )),
              ),
            ),
            Column(
              spacing: AppSpacing.sm,
              children: [
                for (final (index, item) in items.indexed)
                  _LegendRow(item: item, color: colorOf(index, item), total: total),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.item, required this.color, required this.total});

  final ChartItem item;
  final Color color;
  final int total;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final percent = (item.value * 100 / total).round();
    return MergeSemantics(
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
          ),
          Expanded(child: Text(item.label, style: text.bodyMedium)),
          Text('${item.value}', style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
          Text('%$percent',
              style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
