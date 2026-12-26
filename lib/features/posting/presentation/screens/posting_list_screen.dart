import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/permission.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/role_gate.dart';
import '../../../../core/widgets/search_filter_bar.dart';
import '../../domain/entities/posting_filter.dart';
import '../providers/posting_list_controller.dart';
import '../widgets/posting_card.dart';
import '../widgets/posting_filter_sheet.dart';

/// S06 – İlan Listesi: arama, filtre ve sonsuz kaydırma (FR-SRCH-01..04).
class PostingListScreen extends ConsumerStatefulWidget {
  const PostingListScreen({super.key});

  @override
  ConsumerState<PostingListScreen> createState() => _PostingListScreenState();
}

class _PostingListScreenState extends ConsumerState<PostingListScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setFilter(PostingFilter filter) {
    _search.text = filter.keyword;
    ref.read(postingFilterProvider.notifier).set(filter);
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(postingFilterProvider);
    return AppScaffold(
      title: 'İlanlar',
      actions: [
        RoleGate(
          permission: Permission.savedRead,
          child: IconButton(
            tooltip: 'Kayıtlı ilanlar',
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: () => context.push(AppRoutes.savedPostings),
          ),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.sm),
            child: SearchFilterBar(
              controller: _search,
              hint: 'İlan ya da şirket ara',
              activeFilterCount: filter.activeCount,
              onSearch: (text) => _setFilter(filter.withKeyword(text)),
              onFilterTap: () => PostingFilterSheet.show(
                context,
                // Yazılıp henüz aranmamış kelime de kaybolmasın.
                filter.withKeyword(_search.text),
                _setFilter,
              ),
            ),
          ),
          if (!filter.isEmpty) _ActiveFilters(filter: filter, onChanged: _setFilter),
          Expanded(
            child: AsyncValueView<PostingListState>(
              value: ref.watch(postingListControllerProvider),
              onRetry: () => ref.invalidate(postingListControllerProvider),
              isEmpty: (list) => list.postings.isEmpty,
              empty: filter.isEmpty
                  ? const EmptyView(message: 'Şu an yayında ilan yok.', icon: Icons.work_outline)
                  : EmptyView(
                      message: 'Aramanıza uygun ilan bulunamadı.',
                      icon: Icons.search_off,
                      actionLabel: 'Filtreleri temizle',
                      onAction: () => _setFilter(const PostingFilter()),
                    ),
              data: (list) => _PostingList(list: list),
            ),
          ),
        ],
      ),
    );
  }
}

/// Seçili filtreler; çarpıya dokununca o filtre kalkar.
class _ActiveFilters extends StatelessWidget {
  const _ActiveFilters({required this.filter, required this.onChanged});

  final PostingFilter filter;
  final ValueChanged<PostingFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final chips = <(String, Object)>[
      if (filter.keyword.isNotEmpty) ('"${filter.keyword}"', filter.keyword),
      if (filter.city case final city?) (city.name, city),
      if (filter.sector case final sector?) (sector.name, sector),
      if (filter.workMode case final mode?) (mode.displayName, mode),
      if (filter.internshipType case final type?) (type.displayName, type),
    ];
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            for (final (label, value) in chips)
              InputChip(
                label: Text(label),
                deleteButtonTooltipMessage: 'Kaldır',
                onDeleted: () => onChanged(filter.without(value)),
              ),
          ],
        ),
      ),
    );
  }
}

class _PostingList extends ConsumerWidget {
  const _PostingList({required this.list});

  final PostingListState list;

  /// Listenin sonuna bu kadar kalınca sonraki sayfa istenir.
  static const _loadMoreDistance = 400;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(postingListControllerProvider.notifier);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(postingListControllerProvider.future).then((_) {}, onError: (_) {}),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < _loadMoreDistance) controller.loadMore();
          return false;
        },
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.screen),
          itemCount: list.postings.length + (list.hasMore ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (_, index) =>
              index < list.postings.length ? PostingCard(posting: list.postings[index]) : _footer(controller),
        ),
      ),
    );
  }

  Widget _footer(PostingListController controller) => Center(
        child: switch (list) {
          PostingListState(isLoadingMore: true) => const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: CircularProgressIndicator(),
            ),
          PostingListState(:final loadMoreFailure?) => TextButton.icon(
              onPressed: () => controller.loadMore(isRetry: true),
              icon: const Icon(Icons.refresh),
              label: Text('${loadMoreFailure.message} Tekrar dene'),
            ),
          // Liste ekranı doldurmuyorsa kaydırılamaz; sonraki sayfa butonla da istenebilir.
          _ => TextButton(onPressed: controller.loadMore, child: const Text('Daha fazla göster')),
        },
      );
}
