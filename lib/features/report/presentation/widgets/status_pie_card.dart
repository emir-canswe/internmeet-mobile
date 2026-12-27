import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/status_colors.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../application/domain/entities/application_status.dart';
import '../../domain/entities/chart_item.dart';
import 'pie_chart_card.dart';

/// Başvuruların durumlara dağılımı (FR-REP-03, FR-REP-04). Renkler durum etiketleriyle aynıdır.
class StatusPieCard extends StatelessWidget {
  const StatusPieCard({super.key, required this.counts, required this.onRetry});

  final AsyncValue<Map<ApplicationStatus, int>> counts;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<StatusColors>()!;
    final shown = [
      for (final status in ApplicationStatus.values)
        if ((counts.value?[status] ?? 0) > 0) status,
    ];
    return PieChartCard(
      title: 'Başvuru durumları',
      items: counts.whenData((counts) => [
            for (final status in shown) ChartItem(status.displayName, counts[status]!),
          ]),
      colorOf: (index, _) => StatusChip.colorOf(shown[index].code, colors),
      onRetry: onRetry,
    );
  }
}
