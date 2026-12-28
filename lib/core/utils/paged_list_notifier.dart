import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/failure.dart';
import 'list_page.dart';
import 'result.dart';

/// Sonsuz kaydırmalı listenin o ana kadar yüklenen hali.
class PagedList<T> {
  const PagedList(this.items, {this.nextCursor, this.isLoadingMore = false, this.loadMoreFailure});

  final List<T> items;
  final Object? nextCursor;
  final bool isLoadingMore;

  /// Sonraki sayfa yüklenemediyse nedeni; yüklenmiş kayıtlar ekranda kalır.
  final Failure? loadMoreFailure;

  bool get hasMore => nextCursor != null;
}

/// Sayfalama mantığı (NFR-05). İlan ve kullanıcı listesi bundan türer; alt sınıf yalnızca
/// tek sayfanın nasıl okunacağını söyler (Template Method).
abstract class PagedListNotifier<T> extends AsyncNotifier<PagedList<T>> {
  /// [cursor]: önceki sayfadan gelen `nextCursor`; ilk sayfada null.
  Future<Result<ListPage<T>>> fetchPage(Object? cursor);

  /// Alt sınıfın `build` metodunda, bağlı olduğu filtreyi izledikten sonra çağrılır.
  Future<PagedList<T>> loadFirstPage() async => (await fetchPage(null)).when(
        success: (page) => PagedList(page.items, nextCursor: page.nextCursor),
        failure: (failure) => throw failure,
      );

  /// Sonraki sayfayı ekler. Bir kez hata alındıysa yalnızca kullanıcı isteyince ([isRetry]) tekrar denenir.
  Future<void> loadMore({bool isRetry = false}) async {
    final current = state.value;
    if (current == null || state.isLoading || current.isLoadingMore || !current.hasMore) return;
    if (current.loadMoreFailure != null && !isRetry) return;

    final loading = PagedList(current.items, nextCursor: current.nextCursor, isLoadingMore: true);
    state = AsyncData(loading);
    final result = await fetchPage(current.nextCursor);
    // Beklerken filtre değiştiyse gelen sayfa eski filtreye aittir, eklenmez.
    if (!ref.mounted || state.isLoading || !identical(state.value, loading)) return;
    state = AsyncData(result.when(
      success: (page) => PagedList([...current.items, ...page.items], nextCursor: page.nextCursor),
      failure: (failure) =>
          PagedList(current.items, nextCursor: current.nextCursor, loadMoreFailure: failure),
    ));
  }
}
