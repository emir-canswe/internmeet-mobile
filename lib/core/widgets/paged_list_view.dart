import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../utils/paged_list_notifier.dart';

/// [PagedList]'i gösteren liste: sona yaklaşınca sonraki sayfayı ister, aşağı çekince yenilenir.
class PagedListView<T> extends StatelessWidget {
  const PagedListView({
    super.key,
    required this.list,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.onRefresh,
  });

  final PagedList<T> list;
  final Widget Function(T item) itemBuilder;

  /// `isRetry`: kullanıcı hatadan sonra "Tekrar dene"ye bastı.
  final void Function({bool isRetry}) onLoadMore;
  final Future<void> Function() onRefresh;

  /// Listenin sonuna bu kadar kalınca sonraki sayfa istenir.
  static const _loadMoreDistance = 400;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < _loadMoreDistance) onLoadMore();
          return false;
        },
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.screen),
          itemCount: list.items.length + (list.hasMore ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (_, index) => index < list.items.length ? itemBuilder(list.items[index]) : _footer(),
        ),
      ),
    );
  }

  Widget _footer() => Center(
        child: switch (list) {
          PagedList(isLoadingMore: true) => const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: CircularProgressIndicator(),
            ),
          PagedList(:final loadMoreFailure?) => TextButton.icon(
              onPressed: () => onLoadMore(isRetry: true),
              icon: const Icon(Icons.refresh),
              label: Text('${loadMoreFailure.message} Tekrar dene'),
            ),
          // Liste ekranı doldurmuyorsa kaydırılamaz; sonraki sayfa butonla da istenebilir.
          _ => TextButton(onPressed: () => onLoadMore(), child: const Text('Daha fazla göster')),
        },
      );
}
