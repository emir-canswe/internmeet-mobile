import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../student_cv/domain/entities/student_cv.dart';
import '../../../student_cv/presentation/widgets/cv_readonly_view.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/application_detail.dart';
import '../providers/application_providers.dart';
import '../widgets/application_section.dart';
import '../widgets/status_action_bar.dart';
import '../widgets/status_timeline.dart';

/// S19 – Şirketin gördüğü aday: CV, ön yazı, durum geçmişi ve karar butonları (FR-CV-09, FR-APP-06).
class ApplicantDetailScreen extends ConsumerWidget {
  const ApplicantDetailScreen({super.key, required this.applicationId, required this.interviewsBuilder});

  final String applicationId;

  /// "Mülakat" bölümü. Mülakat modülünden gelir ve router'da verilir; böylece iki modül birbirine
  /// karşılıklı bağımlı olmaz (Dependency Inversion).
  final Widget Function(Application application) interviewsBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      title: 'Aday Detayı',
      showNavigation: false,
      body: AsyncValueView<ApplicationDetail>(
        value: ref.watch(applicationDetailProvider(applicationId)),
        onRetry: () => ref.invalidate(applicationDetailProvider(applicationId)),
        data: (detail) => Column(
          children: [
            Expanded(child: _Content(detail, interviews: interviewsBuilder(detail.application))),
            StatusActionBar(application: detail.application),
          ],
        ),
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content(this.detail, {required this.interviews});

  final ApplicationDetail detail;
  final Widget interviews;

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
            spacing: AppSpacing.xl,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(application.studentName, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(application.postingTitle, style: text.bodyLarge),
                  const SizedBox(height: AppSpacing.md),
                  StatusChip(status: application.status.code),
                  interviews,
                ],
              ),
              if (application.coverLetter case final letter?)
                ApplicationSection(title: 'Ön yazı', child: Text(letter, style: text.bodyLarge)),
              ApplicationSection(
                title: 'CV',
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
