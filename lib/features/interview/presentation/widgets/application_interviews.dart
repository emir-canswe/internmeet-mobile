import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../application/domain/entities/application.dart';
import '../../../application/domain/entities/application_status.dart';
import '../../../application/presentation/widgets/application_section.dart';
import '../../domain/entities/interview.dart';
import '../../domain/repositories/interview_repository.dart';
import '../providers/interview_providers.dart';
import 'interview_card.dart';

/// Başvuru detayındaki "Mülakat" bölümü. Öğrenci (S12) yalnızca görür; şirket (S19) planlar ve düzenler.
/// Gösterecek bir şey yoksa yer kaplamaz.
class ApplicationInterviews extends ConsumerWidget {
  const ApplicationInterviews({super.key, required this.application, required this.isCompany});

  final Application application;
  final bool isCompany;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final InterviewFilter filter = (
      applicationId: application.id,
      companyId: isCompany ? application.companyId : null,
      studentId: isCompany ? null : application.studentId,
    );
    final interviews = ref.watch(applicationInterviewsProvider(filter));
    final canSchedule = isCompany &&
        application.status == ApplicationStatus.interview &&
        interviews.hasValue &&
        !interviews.value!.any((interview) => interview.isScheduled);
    final isEmpty = interviews.value?.isEmpty ?? !interviews.hasError;
    if (isEmpty && !canSchedule) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: ApplicationSection(
        title: 'Mülakat',
        isCard: false,
        child: AsyncValueView<List<Interview>>(
          value: interviews,
          onRetry: () => ref.invalidate(applicationInterviewsProvider(filter)),
          data: (interviews) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              if (canSchedule)
                FilledButton.tonalIcon(
                  onPressed: () => context.push(AppRoutes.interviewNewOf(application.id)),
                  icon: const Icon(Icons.event_available_outlined),
                  label: const Text('Mülakat planla'),
                ),
              for (final interview in interviews) ...[
                InterviewCard(interview: interview, showResult: isCompany),
                if (isCompany && interview.isScheduled)
                  OutlinedButton.icon(
                    onPressed: () => context.push(AppRoutes.interviewEditOf(interview.id)),
                    icon: Icon(interview.hasStarted ? Icons.fact_check_outlined : Icons.edit_outlined),
                    label: Text(interview.hasStarted ? 'Sonuç gir veya düzenle' : 'Mülakatı düzenle'),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
