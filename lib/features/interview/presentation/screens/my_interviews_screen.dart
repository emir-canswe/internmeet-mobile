import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_tab_bar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/interview.dart';
import '../providers/interview_providers.dart';
import '../widgets/interview_card.dart';

/// S14 – Öğrencinin mülakatları: Yaklaşan / Geçmiş (FR-INT-03).
class MyInterviewsScreen extends ConsumerWidget {
  const MyInterviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const empty = EmptyView(message: 'Planlanmış mülakatınız yok.', icon: Icons.event_outlined);
    return DefaultTabController(
      length: 2,
      child: AppScaffold(
        title: 'Mülakatlarım',
        showNavigation: false,
        body: AsyncValueView<List<Interview>>(
          value: ref.watch(myInterviewsProvider),
          onRetry: () => ref.invalidate(myInterviewsProvider),
          isEmpty: (interviews) => interviews.isEmpty,
          empty: empty,
          data: (interviews) => Column(
            children: [
              const AppTabBar(labels: ['Yaklaşan', 'Geçmiş']),
              Expanded(
                child: TabBarView(
                  children: [
                    // Liste tarihe göre artan gelir: yaklaşanda en yakın, geçmişte en son olan üstte.
                    _InterviewList(interviews.where((item) => item.isUpcoming).toList(), empty: empty),
                    _InterviewList(
                      interviews.reversed.where((item) => !item.isUpcoming).toList(),
                      empty: const EmptyView(message: 'Geçmiş mülakatınız yok.', icon: Icons.event_outlined),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InterviewList extends StatelessWidget {
  const _InterviewList(this.interviews, {required this.empty});

  final List<Interview> interviews;
  final Widget empty;

  @override
  Widget build(BuildContext context) {
    if (interviews.isEmpty) return empty;
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.screen),
      itemCount: interviews.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) => InterviewCard(
        interview: interviews[index],
        showPosting: true,
        onTap: () => context.push(AppRoutes.applicationDetailOf(interviews[index].applicationId)),
      ),
    );
  }
}
