import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../application/presentation/providers/application_providers.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../interview/domain/entities/interview.dart';
import '../../../interview/presentation/providers/interview_providers.dart';
import '../../../interview/presentation/widgets/interview_card.dart';
import '../../../posting/domain/entities/posting.dart';
import '../../../posting/presentation/widgets/posting_card.dart';
import '../../../report/domain/entities/student_stats.dart';
import '../../../student_cv/domain/entities/student_cv.dart';
import '../../../student_cv/domain/services/cv_completion_calculator.dart';
import '../../../student_cv/presentation/providers/cv_providers.dart';
import '../../../student_cv/presentation/widgets/completion_progress.dart';
import '../providers/dashboard_providers.dart';
import 'home_layout.dart';
import 'home_section.dart';
import 'quick_action_tile.dart';

/// Öğrencinin ana sayfası: CV doluluğu, başvuru özeti, yaklaşan mülakat ve son ilanlar.
class StudentHomeView extends ConsumerWidget {
  const StudentHomeView({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HomeLayout(
      user: user,
      headerAction: const _SearchShortcut(),
      onRefresh: () => ref
        ..invalidate(myCvProvider)
        ..invalidate(myApplicationsProvider)
        ..invalidate(myInterviewsProvider)
        ..invalidate(latestOpenPostingsProvider),
      children: [
        AsyncValueView<StudentCv>(
          value: ref.watch(myCvProvider),
          onRetry: () => ref.invalidate(myCvProvider),
          compact: true,
          data: _CvCard.new,
        ),
        HomeSection(
          title: 'Başvurularım',
          onSeeAll: () => context.go(AppRoutes.myApplications),
          child: const _ApplicationStats(),
        ),
        const QuickActionTile(label: 'Raporlarım', icon: Icons.bar_chart_outlined, route: AppRoutes.reports, push: true),
        HomeSection(
          title: 'Yaklaşan mülakat',
          onSeeAll: () => context.push(AppRoutes.myInterviews),
          child: AsyncValueView<Interview?>(
            // Liste tarihe göre artan gelir; ilki en yakın olandır.
            value: ref
                .watch(myInterviewsProvider)
                .whenData((interviews) => interviews.where((item) => item.isUpcoming).firstOrNull),
            onRetry: () => ref.invalidate(myInterviewsProvider),
            compact: true,
            isEmpty: (interview) => interview == null,
            empty: const EmptyView(
              message: 'Planlanmış mülakatınız yok.',
              icon: Icons.event_outlined,
              compact: true,
            ),
            data: (interview) => InterviewCard(
              interview: interview!,
              showPosting: true,
              onTap: () => context.push(AppRoutes.applicationDetailOf(interview.applicationId)),
            ),
          ),
        ),
        HomeSection(
          title: 'Son ilanlar',
          onSeeAll: () => context.go(AppRoutes.postings),
          child: AsyncValueView<List<Posting>>(
            value: ref.watch(suggestedPostingsProvider),
            onRetry: () => ref.invalidate(latestOpenPostingsProvider),
            compact: true,
            isEmpty: (postings) => postings.isEmpty,
            empty: EmptyView(
              // Bütün açık ilanlara başvurmuş öğrenciye "ilan yok" demek yanıltır.
              message: ref.watch(latestOpenPostingsProvider).value?.isEmpty ?? true
                  ? 'Şu an yayında ilan bulunmuyor.'
                  : 'Son ilanların hepsine başvurdunuz.',
              icon: Icons.work_outline,
              compact: true,
            ),
            data: (postings) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [for (final posting in postings) PostingCard(posting: posting)],
            ),
          ),
        ),
      ],
    );
  }
}

class _CvCard extends StatelessWidget {
  const _CvCard(this.cv);

  final StudentCv cv;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        CompletionProgress(cv: cv),
        if (!CvCompletionCalculator.calculate(cv).isComplete)
          AppButton(label: 'CV\'ni tamamla', onPressed: () => context.go(AppRoutes.cvProfile)),
      ],
    );
  }
}

/// Başvuru özeti (FR-REP-04).
class _ApplicationStats extends ConsumerWidget {
  const _ApplicationStats();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(myApplicationsProvider).whenData(StudentStats.of);
    StatCard card(String label, IconData icon, int Function(StudentStats stats) read) => StatCard(
          label: label,
          icon: icon,
          value: stats.whenData(read),
          onRetry: () => ref.invalidate(myApplicationsProvider),
          onTap: () => context.go(AppRoutes.myApplications),
        );
    return StatGrid(cards: [
      card('Toplam', Icons.assignment_outlined, (stats) => stats.total),
      card('Bekleyen', Icons.hourglass_empty, (stats) => stats.ongoing),
      card('Kabul', Icons.check_circle_outline, (stats) => stats.accepted),
      card('Red', Icons.cancel_outlined, (stats) => stats.rejected),
    ]);
  }
}

/// Arama kutusu görünümlü kısayol; ilan listesini açar.
class _SearchShortcut extends StatelessWidget {
  const _SearchShortcut();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      child: Material(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.go(AppRoutes.postings),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 14),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Icon(Icons.search, color: scheme.primary),
                Expanded(
                  child: Text(
                    'Staj ilanı ara',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
