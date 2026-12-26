import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../domain/entities/posting.dart';
import '../providers/posting_providers.dart';
import '../widgets/posting_action_bar.dart';
import '../widgets/posting_details.dart';
import '../widgets/save_posting_button.dart';

/// S07 – İlan Detayı.
class PostingDetailScreen extends ConsumerWidget {
  const PostingDetailScreen({super.key, required this.postingId, required this.applyButtonBuilder});

  final String postingId;

  /// "Başvur" butonu. Başvuru modülünden gelir ve router'da verilir; böylece ilan modülü başvuru
  /// modülüne bağımlı olmaz (Dependency Inversion).
  final Widget Function(Posting posting) applyButtonBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posting = ref.watch(postingByIdProvider(postingId));
    return AppScaffold(
      title: 'İlan Detayı',
      showNavigation: false,
      actions: [
        if (posting.value case final posting?) SavePostingButton(posting: posting),
      ],
      body: AsyncValueView<Posting>(
        value: posting,
        onRetry: () => ref.invalidate(postingByIdProvider(postingId)),
        data: (posting) => Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
                    child: PostingDetails(posting: posting),
                  ),
                ),
              ),
            ),
            PostingActionBar(posting: posting, applyButtonBuilder: applyButtonBuilder),
          ],
        ),
      ),
    );
  }
}
