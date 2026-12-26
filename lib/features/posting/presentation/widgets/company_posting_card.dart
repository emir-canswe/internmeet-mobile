import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../company/domain/entities/company.dart';
import '../../domain/entities/posting.dart';
import '../../domain/entities/posting_status.dart';
import '../providers/posting_action_controller.dart';
import 'posting_actions.dart';

/// "İlanlarım" ekranındaki kart: başvuru sayısı, kontenjan doluluğu ve işlem menüsü (S16).
class CompanyPostingCard extends ConsumerWidget {
  const CompanyPostingCard({super.key, required this.posting, required this.company});

  final Posting posting;
  final Company company;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final info = posting.info;

    // Yayında olup süresi dolan ilan "Süresi doldu" görünür (POST-R7).
    final warning = posting.isPublished && posting.isExpired
        ? PostingClosedReason.deadline.displayName
        : posting.closedReason?.displayName;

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
        onTap: () => context.push(AppRoutes.postingDetailOf(posting.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.xs, AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(info.title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  _menu(context, ref),
                ],
              ),
              if (warning != null) ...[
                Text(warning, style: text.labelLarge?.copyWith(color: scheme.error)),
                const SizedBox(height: AppSpacing.sm),
              ],
              Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.xs,
                children: [
                  Text('Başvuru: ${posting.applicationCount}', style: muted),
                  Text('Kontenjan: ${posting.acceptedCount}/${info.quota}', style: muted),
                  Text('Son başvuru: ${AppDateFormat.date(info.deadline)}', style: muted),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: LinearProgressIndicator(
                  value: info.quota == 0 ? 0 : posting.acceptedCount / info.quota,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                  semanticsLabel: 'Kontenjan doluluğu',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menu(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(postingActionControllerProvider).isLoading;
    return PopupMenuButton<VoidCallback>(
      tooltip: 'İşlemler',
      enabled: !isBusy,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: () => context.push(AppRoutes.postingEditOf(posting.id)),
          child: const Text('Düzenle'),
        ),
        if (posting.isPublished)
          PopupMenuItem(
            value: () => PostingActions.close(context, ref, posting, company),
            child: const Text('Kapat'),
          )
        else if (company.isApproved && !posting.isRemovedByCareerCenter)
          PopupMenuItem(
            value: () => PostingActions.publish(context, ref, posting, company),
            child: const Text('Yayına al'),
          ),
        if (posting.canBeDeleted)
          PopupMenuItem(
            value: () => PostingActions.delete(context, ref, posting),
            child: const Text('Sil'),
          ),
      ],
    );
  }
}
