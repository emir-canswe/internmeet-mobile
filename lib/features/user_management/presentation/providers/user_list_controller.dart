import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/list_page.dart';
import '../../../../core/utils/paged_list_notifier.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/user_filter.dart';
import 'user_management_providers.dart';

/// Seçili arama ve rol. Değişince liste baştan yüklenir.
final userFilterProvider = NotifierProvider.autoDispose<UserFilterNotifier, UserFilter>(UserFilterNotifier.new);

class UserFilterNotifier extends Notifier<UserFilter> {
  @override
  UserFilter build() => const UserFilter();

  void set(UserFilter filter) => state = filter;
}

final userListControllerProvider =
    AsyncNotifierProvider.autoDispose<UserListController, PagedList<AppUser>>(UserListController.new,
        retry: noRetry);

/// Kullanıcıların sonsuz kaydırmalı listesi (FR-ADM-01, USR-R6).
class UserListController extends PagedListNotifier<AppUser> {
  @override
  Future<PagedList<AppUser>> build() {
    ref.watch(userFilterProvider);
    return loadFirstPage();
  }

  @override
  Future<Result<ListPage<AppUser>>> fetchPage(Object? cursor) =>
      ref.read(searchUsersUseCaseProvider)(ref.read(userFilterProvider), cursor: cursor);

  /// Değişen kullanıcıyı yerinde günceller; liste baştan yüklenip en üste kaymaz.
  /// Yeni rolü seçili filtreye uymuyorsa listeden çıkar.
  void replace(AppUser user) {
    final current = state.value;
    if (current == null || state.isLoading) return;
    final role = ref.read(userFilterProvider).role;
    state = AsyncData(PagedList(
      [
        for (final item in current.items)
          if (item.uid != user.uid) item else if (role == null || role == user.role) user,
      ],
      nextCursor: current.nextCursor,
      loadMoreFailure: current.loadMoreFailure,
    ));
  }
}
