import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../domain/entities/chart_item.dart';
import 'chart_card.dart';

/// Yatay çubuk grafik. İlan adları uzun olduğu için çubuklar yatay çizilir; sayı çubuğun ucunda yazar.
class BarChartCard extends StatelessWidget {
  const BarChartCard({super.key, required this.title, required this.items, required this.onRetry});

  final String title;
  final AsyncValue<List<ChartItem>> items;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ChartCard<List<ChartItem>>(
      title: title,
      value: items,
      isEmpty: (items) => items.isEmpty,
      onRetry: onRetry,
      chart: (items) => Semantics(
        label: items.map((item) => '${item.label}: ${item.value}').join(', '),
        child: ExcludeSemantics(child: _Bars(items)),
      ),
    );
  }
}

class _Bars extends StatelessWidget {
  const _Bars(this.items);

  final List<ChartItem> items;

  static const _labelLines = 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final labelStyle = text.bodySmall!.copyWith(color: scheme.onSurface);
    // Satır, büyütülmüş yazıda da iki satırlık ilan adını alacak kadar yüksektir.
    final rowHeight =
        MediaQuery.textScalerOf(context).scale(labelStyle.fontSize!) * 1.4 * _labelLines + AppSpacing.md;
    const hidden = AxisTitles();
    return LayoutBuilder(builder: (context, constraints) {
      final labelWidth = constraints.maxWidth * 0.45;
      return SizedBox(
        height: rowHeight * items.length,
        child: BarChart(BarChartData(
          rotationQuarterTurns: 1, // dikey çubukları yatay yapar; alt başlıklar sola geçer
          alignment: BarChartAlignment.spaceAround,
          minY: 0,
          maxY: items.map((item) => item.value).reduce(max) * 1.25, // uçtaki sayıya yer kalsın
          barTouchData: const BarTouchData(enabled: false),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: hidden,
            leftTitles: hidden,
            rightTitles: hidden,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: labelWidth,
                getTitlesWidget: (x, meta) => SideTitleWidget(
                  meta: meta,
                  space: 0,
                  child: SizedBox(
                    width: labelWidth,
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: Text(
                        items[x.toInt()].label,
                        maxLines: _labelLines,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          barGroups: [
            for (final (index, item) in items.indexed)
              BarChartGroupData(x: index, barRods: [
                BarChartRodData(
                  toY: item.value.toDouble(),
                  width: 18,
                  color: scheme.primary,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  label: BarChartRodLabel(
                    text: '${item.value}',
                    style: text.bodyMedium!.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
                  ),
                ),
              ]),
          ],
        )),
      );
    });
  }
}
