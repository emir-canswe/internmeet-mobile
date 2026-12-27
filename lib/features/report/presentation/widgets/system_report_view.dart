import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/chart_colors.dart';
import '../../../../core/widgets/refreshable_page.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../domain/entities/system_count.dart';
import '../../domain/services/chart_items.dart';
import '../providers/report_providers.dart';
import 'bar_chart_card.dart';
import 'pie_chart_card.dart';
import 'system_stat_card.dart';

/// Kariyer merkezi ve yöneticinin raporu: sistem geneli (FR-REP-01, FR-REP-02).
class SystemReportView extends ConsumerWidget {
  const SystemReportView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<ChartColors>()!;
    return RefreshablePage(
      onRefresh: () => ref
        ..invalidate(systemCountProvider)
        ..invalidate(acceptanceRateProvider)
        ..invalidate(sectorDistributionProvider)
        ..invalidate(mostAppliedPostingsProvider),
      children: [
        StatGrid(cards: [
          const SystemStatCard(SystemCount.students),
          const SystemStatCard(SystemCount.companies),
          const SystemStatCard(SystemCount.publishedPostings),
          const SystemStatCard(SystemCount.applications),
          StatCard(
            label: 'Kabul oranı',
            icon: Icons.percent,
            value: ref.watch(acceptanceRateProvider).whenData((rate) => rate.label),
            onRetry: () => ref.invalidate(acceptanceRateProvider),
          ),
        ]),
        PieChartCard(
          title: 'Sektörlere göre yayındaki ilanlar',
          items: ref.watch(sectorDistributionProvider),
          colorOf: (index, item) =>
              item.label == ChartItems.otherLabel || index >= colors.series.length ? colors.other : colors.series[index],
          onRetry: () => ref.invalidate(sectorDistributionProvider),
        ),
        BarChartCard(
          title: 'En çok başvuru alan ilanlar',
          items: ref.watch(mostAppliedPostingsProvider),
          onRetry: () => ref.invalidate(mostAppliedPostingsProvider),
        ),
      ],
    );
  }
}
