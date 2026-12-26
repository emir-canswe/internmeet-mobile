import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/session/session.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../auth/presentation/providers/current_user_provider.dart';
import '../../domain/entities/posting.dart';
import '../providers/posting_action_controller.dart';
import 'apply_button.dart';
import 'posting_actions.dart';

/// S07'nin altında sabit duran, role göre değişen butonlar. Rolün yapabileceği işlem yoksa boştur.
class PostingActionBar extends ConsumerWidget {
  const PostingActionBar({super.key, required this.posting});

  final Posting posting;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buttons = switch (ref.watch(sessionProvider).role) {
      AppRole.guest || AppRole.student => ApplyButton(posting: posting),
      AppRole.company when ref.watch(currentUserProvider).value?.companyId == posting.companyId => Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () => context.push(AppRoutes.postingEditOf(posting.id)),
                child: const Text('Düzenle'),
              ),
            ),
            Expanded(
              child: AppButton(
                label: 'Başvuruları gör',
                onPressed: () => context.push(AppRoutes.companyApplications),
              ),
            ),
          ],
        ),
      AppRole.careerCenter when posting.isPublished => AppButton(
          label: 'Yayından kaldır',
          icon: Icons.block,
          isLoading: ref.watch(postingActionControllerProvider).isLoading,
          onPressed: () => PostingActions.remove(context, ref, posting),
        ),
      _ => null,
    };
    if (buttons == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
              child: buttons,
            ),
          ),
        ),
      ),
    );
  }
}
