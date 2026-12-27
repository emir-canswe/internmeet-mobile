import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/refreshable_page.dart';
import '../../../posting/presentation/providers/posting_providers.dart';
import '../../domain/services/chart_items.dart';
import '../providers/report_providers.dart';
import 'bar_chart_card.dart';
import 'status_pie_card.dart';

/// Şirketin raporu: yalnızca kendi ilanları ve başvuruları (FR-REP-03, REP-R4).
class CompanyReportView extends ConsumerWidget {
  const CompanyReportView({super.key, required this.companyId});

  final String companyId;

  /// Grafik okunur kalsın diye en çok bu kadar ilan çizilir.
  static const _maxPostings = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final distribution = companyStatusDistributionProvider(companyId);
    return RefreshablePage(
      onRefresh: () => ref
        ..invalidate(myPostingsProvider)
        ..invalidate(distribution),
      children: [
        BarChartCard(
          title: 'İlan başına başvuru',
          items: ref
              .watch(myPostingsProvider)
              .whenData((postings) => ChartItems.mostApplied(postings, max: _maxPostings)),
          onRetry: () => ref.invalidate(myPostingsProvider),
        ),
        StatusPieCard(counts: ref.watch(distribution), onRetry: () => ref.invalidate(distribution)),
      ],
    );
  }
}
