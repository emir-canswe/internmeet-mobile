import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../posting/presentation/providers/posting_providers.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/application_status.dart';
import '../../domain/services/application_status_policy.dart';
import '../providers/application_action_controller.dart';
import 'rejection_sheet.dart';

/// S19'un alt butonları: yalnızca izin verilen durum geçişleri görünür (`06` §3.1).
/// Sonuçlanmış başvuruda hiçbir şey göstermez (APP-R1).
class StatusActionBar extends ConsumerWidget {
  const StatusActionBar({super.key, required this.application});

  final Application application;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Buton yokken de telefonun gezinme çubuğuna yer bırakılır.
    if (ApplicationStatusPolicy.isFinal(application.status)) {
      return const SafeArea(top: false, child: SizedBox.shrink());
    }
    bool can(ApplicationStatus to) => ApplicationStatusPolicy.canCompanyChange(application.status, to);

    final isLoading = ref.watch(applicationActionControllerProvider).isLoading;
    final posting = ref.watch(postingByIdProvider(application.postingId)).value;
    final isQuotaFull = posting != null && posting.remainingQuota == 0;

    final page = Scaffold.of(context).context; // başvuru sonuçlanınca butonlar kaybolur, sayfa kalır
    Future<bool> change(ApplicationStatus to, String success) async {
      final failure =
          await ref.read(applicationActionControllerProvider.notifier).changeStatus(application, to);
      if (page.mounted) showAppSnackBar(page, failure?.message ?? success, isError: failure != null);
      return failure == null;
    }

    /// Aday mülakat aşamasına geçer, ardından mülakat formu açılır (S20).
    Future<void> callToInterview() async {
      final changed = await change(ApplicationStatus.interview, 'Aday mülakat aşamasına alındı.');
      if (changed && page.mounted) page.push(AppRoutes.interviewNewOf(application.id));
    }

    Future<void> accept() async {
      final confirmed = await ConfirmDialog.show(
        context,
        title: 'Başvuru kabul edilsin mi?',
        message: '${application.studentName} staja kabul edilir. Bu işlem geri alınamaz.',
        confirmLabel: 'Kabul et',
      );
      if (confirmed && context.mounted) await change(ApplicationStatus.accepted, 'Başvuru kabul edildi.');
    }

    final scheme = Theme.of(context).colorScheme;
    final outlined = OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52));
    return BottomActionBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (can(ApplicationStatus.reviewing))
            AppButton(
              label: 'İncelemeye al',
              isLoading: isLoading,
              onPressed: () => change(ApplicationStatus.reviewing, 'Başvuru incelemeye alındı.'),
            ),
          if (can(ApplicationStatus.interview))
            AppButton(
              label: 'Mülakata çağır',
              isLoading: isLoading,
              onPressed: callToInterview,
            ),
          if (isQuotaFull && can(ApplicationStatus.accepted))
            Text('Kontenjan dolu', textAlign: TextAlign.center, style: TextStyle(color: scheme.error)),
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: OutlinedButton(
                  style: outlined.copyWith(
                    foregroundColor: isLoading ? null : WidgetStatePropertyAll(scheme.error),
                    side: WidgetStatePropertyAll(BorderSide(color: scheme.error)),
                  ),
                  onPressed: isLoading ? null : () => RejectionSheet.show(context, application),
                  child: const Text('Reddet'),
                ),
              ),
              if (can(ApplicationStatus.accepted))
                Expanded(
                  child: OutlinedButton(
                    style: outlined,
                    onPressed: isLoading || isQuotaFull ? null : accept,
                    child: const Text('Kabul et'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
