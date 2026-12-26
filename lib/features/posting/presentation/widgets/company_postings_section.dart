import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/posting.dart';
import '../providers/posting_providers.dart';
import 'posting_card.dart';

/// Herkese açık şirket sayfasındaki (S08) ilan listesi.
class CompanyPostingsSection extends ConsumerWidget {
  const CompanyPostingsSection({super.key, required this.companyId});

  final String companyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView<List<Posting>>(
      value: ref.watch(companyPublishedPostingsProvider(companyId)),
      onRetry: () => ref.invalidate(companyPublishedPostingsProvider(companyId)),
      isEmpty: (postings) => postings.isEmpty,
      empty: const EmptyView(
        message: 'Bu şirketin şu an açık ilanı yok.',
        icon: Icons.work_outline,
        compact: true,
      ),
      data: (postings) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [for (final posting in postings) PostingCard(posting: posting)],
      ),
    );
  }
}
