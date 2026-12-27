import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../application/domain/entities/application_detail.dart';
import '../../../application/domain/entities/application_status.dart';
import '../../../application/presentation/providers/application_providers.dart';
import '../../domain/entities/interview.dart';
import '../providers/interview_providers.dart';
import '../widgets/interview_form.dart';

/// S20 – Mülakat Planla / Düzenle.
class InterviewFormScreen extends ConsumerWidget {
  const InterviewFormScreen.schedule({super.key, required String this.applicationId}) : interviewId = null;

  const InterviewFormScreen.edit({super.key, required String this.interviewId}) : applicationId = null;

  final String? applicationId;
  final String? interviewId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      title: interviewId == null ? 'Mülakat Planla' : 'Mülakatı Düzenle',
      showNavigation: false,
      body: interviewId == null ? _schedule(ref, applicationId!) : _edit(ref, interviewId!),
    );
  }

  Widget _schedule(WidgetRef ref, String applicationId) => AsyncValueView<ApplicationDetail>(
        value: ref.watch(applicationDetailProvider(applicationId)),
        onRetry: () => ref.invalidate(applicationDetailProvider(applicationId)),
        isEmpty: (detail) => detail.application.status != ApplicationStatus.interview,
        empty: const EmptyView(
          message: 'Bu başvuru mülakat aşamasında değil.',
          icon: Icons.event_busy_outlined,
        ),
        data: (detail) => InterviewForm.schedule(detail.application),
      );

  Widget _edit(WidgetRef ref, String interviewId) => AsyncValueView<Interview>(
        value: ref.watch(interviewByIdProvider(interviewId)),
        onRetry: () => ref.invalidate(interviewByIdProvider(interviewId)),
        isEmpty: (interview) => !interview.isScheduled,
        empty: const EmptyView(
          message: 'Bu mülakat sonuçlanmış ya da iptal edilmiş.',
          icon: Icons.event_busy_outlined,
        ),
        data: InterviewForm.edit,
      );
}
