import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/application_detail.dart';
import '../../domain/services/application_status_policy.dart';
import '../providers/application_action_controller.dart';
import '../providers/application_providers.dart';
import '../widgets/application_section.dart';
import '../widgets/status_timeline.dart';

/// S12 – Öğrencinin gördüğü başvuru detayı ve durum geçmişi (FR-APP-04, FR-APP-09).
class ApplicationDetailScreen extends ConsumerWidget {
  const ApplicationDetailScreen({super.key, required this.applicationId, required this.interviewsBuilder});

  final String applicationId;

  /// "Mülakat" bölümü. Mülakat modülünden gelir ve router'da verilir; böylece iki modül birbirine
  /// karşılıklı bağımlı olmaz (Dependency Inversion).
  final Widget Function(Application application) interviewsBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      title: 'Başvuru Detayı',
      showNavigation: false,
      body: AsyncValueView<ApplicationDetail>(
        value: ref.watch(applicationDetailProvider(applicationId)),
        onRetry: () => ref.invalidate(applicationDetailProvider(applicationId)),
        data: (detail) => Column(
          children: [
            Expanded(child: _Content(detail, interviews: interviewsBuilder(detail.application))),
            if (ApplicationStatusPolicy.canStudentWithdraw(detail.application.status))
              BottomActionBar(child: _WithdrawButton(detail.application)),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content(this.detail, {required this.interviews});

  final ApplicationDetail detail;
  final Widget interviews;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final application = detail.application;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xl,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(application.postingTitle, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(application.companyName, style: text.bodyLarge),
                  const SizedBox(height: AppSpacing.md),
                  StatusChip(status: application.status.code),
                  TextButton.icon(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => context.push(AppRoutes.postingDetailOf(application.postingId)),
                    icon: const Icon(Icons.work_outline),
                    label: const Text('İlanı gör'),
                  ),
                  interviews,
                ],
              ),
              ApplicationSection(title: 'Durum geçmişi', child: StatusTimeline(history: detail.history)),
              if (application.coverLetter case final letter?)
                ApplicationSection(title: 'Ön yazı', child: Text(letter, style: text.bodyLarge)),
            ],
          ),
        ),
      ),
    );
  }
}

class _WithdrawButton extends ConsumerWidget {
  const _WithdrawButton(this.application);

  final Application application;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(applicationActionControllerProvider).isLoading;
    final page = Scaffold.of(context).context; // başvuru geri çekilince bu buton kaybolur

    Future<void> withdraw() async {
      final confirmed = await ConfirmDialog.show(
        context,
        title: 'Başvuru geri çekilsin mi?',
        message: 'Bu ilana yeniden başvuramazsınız.',
        confirmLabel: 'Geri çek',
        isDestructive: true,
      );
      if (!confirmed || !context.mounted) return;
      final failure = await ref.read(applicationActionControllerProvider.notifier).withdraw(application);
      if (page.mounted) {
        showAppSnackBar(page, failure?.message ?? 'Başvurunuz geri çekildi.', isError: failure != null);
      }
    }

    final color = Theme.of(context).colorScheme.error;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        foregroundColor: color,
        side: BorderSide(color: color),
      ),
      onPressed: isLoading ? null : withdraw,
      child: const Text('Başvuruyu geri çek'),
    );
  }
}
