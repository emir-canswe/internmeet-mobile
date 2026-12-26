import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/posting.dart';
import '../../domain/entities/posting_filter.dart';
import '../../domain/entities/posting_page.dart';
import 'posting_providers.dart';

/// Seçili arama ve filtreler. Değişince liste baştan yüklenir.
final postingFilterProvider =
    NotifierProvider.autoDispose<PostingFilterNotifier, PostingFilter>(PostingFilterNotifier.new);

class PostingFilterNotifier extends Notifier<PostingFilter> {
  @override
  PostingFilter build() => const PostingFilter();

  void set(PostingFilter filter) => state = filter;
}

/// Listenin o ana kadar yüklenen hali.
class PostingListState {
  const PostingListState(this.postings, {this.nextCursor, this.isLoadingMore = false, this.loadMoreFailure});

  final List<Posting> postings;
  final Object? nextCursor;
  final bool isLoadingMore;

  /// Sonraki sayfa yüklenemediyse nedeni; yüklenmiş ilanlar ekranda kalır.
  final Failure? loadMoreFailure;

  bool get hasMore => nextCursor != null;
}

final postingListControllerProvider =
    AsyncNotifierProvider.autoDispose<PostingListController, PostingListState>(PostingListController.new,
        retry: noRetry);

/// Yayındaki ilanların sonsuz kaydırmalı listesi (FR-SRCH-01..04).
class PostingListController extends AsyncNotifier<PostingListState> {
  @override
  Future<PostingListState> build() async {
    final result = await ref.watch(getPublishedPostingsUseCaseProvider)(ref.watch(postingFilterProvider));
    return result.when(
      success: (page) => PostingListState(page.postings, nextCursor: page.nextCursor),
      failure: (failure) => throw failure,
    );
  }

  /// Sonraki sayfayı ekler. Bir kez hata alındıysa yalnızca kullanıcı isteyince ([isRetry]) tekrar denenir.
  Future<void> loadMore({bool isRetry = false}) async {
    final current = state.value;
    if (current == null || state.isLoading || current.isLoadingMore || !current.hasMore) return;
    if (current.loadMoreFailure != null && !isRetry) return;

    final loading = PostingListState(current.postings, nextCursor: current.nextCursor, isLoadingMore: true);
    state = AsyncData(loading);
    final result = await ref.read(getPublishedPostingsUseCaseProvider)(
      ref.read(postingFilterProvider),
      cursor: current.nextCursor,
    );
    // Beklerken filtre değiştiyse gelen sayfa eski filtreye aittir, eklenmez.
    if (!ref.mounted || state.isLoading || !identical(state.value, loading)) return;
    state = AsyncData(result.when(
      success: (PostingPage page) =>
          PostingListState([...current.postings, ...page.postings], nextCursor: page.nextCursor),
      failure: (failure) =>
          PostingListState(current.postings, nextCursor: current.nextCursor, loadMoreFailure: failure),
    ));
  }
}
