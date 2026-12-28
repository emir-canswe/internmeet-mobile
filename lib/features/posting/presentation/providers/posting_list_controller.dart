import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/list_page.dart';
import '../../../../core/utils/paged_list_notifier.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/posting.dart';
import '../../domain/entities/posting_filter.dart';
import 'posting_providers.dart';

/// Seçili arama ve filtreler. Değişince liste baştan yüklenir.
final postingFilterProvider =
    NotifierProvider.autoDispose<PostingFilterNotifier, PostingFilter>(PostingFilterNotifier.new);

class PostingFilterNotifier extends Notifier<PostingFilter> {
  @override
  PostingFilter build() => const PostingFilter();

  void set(PostingFilter filter) => state = filter;
}

final postingListControllerProvider =
    AsyncNotifierProvider.autoDispose<PostingListController, PagedList<Posting>>(PostingListController.new,
        retry: noRetry);

/// Yayındaki ilanların sonsuz kaydırmalı listesi (FR-SRCH-01..04).
class PostingListController extends PagedListNotifier<Posting> {
  @override
  Future<PagedList<Posting>> build() {
    ref.watch(postingFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<Result<ListPage<Posting>>> fetchPage(Object? cursor) =>
      ref.read(getPublishedPostingsUseCaseProvider)(ref.read(postingFilterProvider), cursor: cursor);
}
