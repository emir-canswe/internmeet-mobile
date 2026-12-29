import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../student_cv/domain/entities/student_cv.dart';
import '../../../student_cv/presentation/widgets/cv_readonly_view.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/application_detail.dart';
import '../providers/application_providers.dart';
import '../widgets/application_header.dart';
import '../widgets/application_section.dart';
import '../widgets/status_action_bar.dart';
import '../widgets/status_timeline.dart';

/// S19 – Şirketin gördüğü aday: CV, ön yazı, durum geçmişi ve karar butonları (FR-CV-09, FR-APP-06).
/// S30 – Aynı sayfanın salt okunur hali: kariyer merkezi ve admin başvuruyu inceler, değiştiremez (FR-CAR-03).
class ApplicantDetailScreen extends ConsumerWidget {
  const ApplicantDetailScreen({super.key, required this.applicationId, required this.interviewsBuilder});

  const ApplicantDetailScreen.readOnly({super.key, required this.applicationId}) : interviewsBuilder = null;

  final String applicationId;

  /// "Mülakat" bölümü. Mülakat modülünden gelir ve router'da verilir; böylece iki modül birbirine
  /// karşılıklı bağımlı olmaz (Dependency Inversion).
  /// Salt okunur sayfada null'dır; mülakatlar şirket ile öğrenci arasındadır (02 §15).
  final Widget Function(Application application)? interviewsBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      title: interviewsBuilder == null ? 'Başvuru Detayı' : 'Aday Detayı',
      showNavigation: false,
      body: AsyncValueView<ApplicationDetail>(
        value: ref.watch(applicationDetailProvider(applicationId)),
        onRetry: () => ref.invalidate(applicationDetailProvider(applicationId)),
        data: (detail) => Column(
          children: [
            Expanded(child: _Content(detail, interviews: interviewsBuilder?.call(detail.application))),
            if (interviewsBuilder != null)
              StatusActionBar(application: detail.application)
            else
              const SafeArea(top: false, child: SizedBox.shrink()), // gezinme çubuğunun payı
          ],
        ),
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content(this.detail, {this.interviews});

  final ApplicationDetail detail;

  /// null ise sayfa salt okunurdur.
  final Widget? interviews;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final application = detail.application;
    final cvProvider = applicantCvProvider(application.studentId);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ApplicationHeader(
                    avatarName: application.studentName,
                    title: application.studentName,
                    subtitle: interviews == null
                        ? '${application.postingTitle} · ${application.companyName}'
                        : application.postingTitle,
                    status: application.status,
                    action: interviews == null
                        ? TextButton.icon(
                            onPressed: () => context.push(AppRoutes.postingDetailOf(application.postingId)),
                            icon: const Icon(Icons.work_outline, size: 18),
                            label: const Text('İlanı gör'),
                          )
                        : null,
                  ),
                  ?interviews,
                ],
              ),
              if (application.coverLetter case final letter?)
                ApplicationSection(title: 'Ön yazı', child: Text(letter, style: text.bodyLarge)),
              ApplicationSection(
                title: 'CV',
                isCard: false,
                child: AsyncValueView<StudentCv>(
                  value: ref.watch(cvProvider),
                  onRetry: () => ref.invalidate(cvProvider),
                  data: (cv) => CvReadonlyView(cv: cv),
                ),
              ),
              ApplicationSection(title: 'Durum geçmişi', child: StatusTimeline(history: detail.history)),
            ],
          ),
        ),
      ),
    );
  }
}
