import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/refreshable_page.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../application/domain/entities/application_status.dart';
import '../../../application/presentation/providers/application_providers.dart';
import '../../../interview/domain/entities/interview_status.dart';
import '../../../interview/presentation/providers/interview_providers.dart';
import '../../domain/entities/student_stats.dart';
import 'status_pie_card.dart';

/// Öğrencinin raporu: yalnızca kendi başvuruları (FR-REP-04, REP-R4).
class StudentReportView extends ConsumerWidget {
  const StudentReportView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applications = ref.watch(myApplicationsProvider);
    final stats = applications.whenData(StudentStats.of);
    void retryApplications() => ref.invalidate(myApplicationsProvider);
    return RefreshablePage(
      onRefresh: () => ref
        ..invalidate(myApplicationsProvider)
        ..invalidate(myInterviewsProvider),
      children: [
        StatGrid(cards: [
          StatCard(
            label: 'Toplam başvuru',
            icon: Icons.assignment_outlined,
            value: stats.whenData((stats) => stats.total),
            onRetry: retryApplications,
          ),
          StatCard(
            label: 'Mülakat',
            icon: Icons.event_outlined,
            value: ref.watch(myInterviewsProvider).whenData((interviews) =>
                interviews.where((interview) => interview.status != InterviewStatus.cancelled).length),
            onRetry: () => ref.invalidate(myInterviewsProvider),
          ),
          StatCard(
            label: 'Kabul',
            icon: Icons.check_circle_outline,
            value: stats.whenData((stats) => stats.accepted),
            onRetry: retryApplications,
          ),
        ]),
        StatusPieCard(
          counts: applications.whenData((applications) => {
                for (final status in ApplicationStatus.values)
                  status: applications.where((application) => application.status == status).length,
              }),
          onRetry: retryApplications,
        ),
      ],
    );
  }
}
