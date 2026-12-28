import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/paged_list_notifier.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/search_filter_bar.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/user_filter.dart';
import '../providers/user_list_controller.dart';
import '../widgets/user_tile.dart';

/// S25 – Kullanıcı Yönetimi (FR-ADM-01..03). Yalnızca admin; route guard ve Firestore kuralları denetler.
class UserManagementScreen extends ConsumerStatefulWidget {
  const UserManagementScreen({super.key});

  @override
  ConsumerState<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends ConsumerState<UserManagementScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setFilter(UserFilter filter) {
    _search.text = filter.emailPrefix;
    ref.read(userFilterProvider.notifier).set(filter);
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(userFilterProvider);
    return AppScaffold(
      title: 'Kullanıcılar',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, 0),
            child: SearchFilterBar(
              controller: _search,
              hint: 'E-postanın başını yazın',
              onSearch: (text) => _setFilter(filter.withEmailPrefix(text)),
            ),
          ),
          ChoiceChipBar(
            values: AppRole.assignable,
            labelOf: (role) => role.displayName,
            selected: filter.role,
            // Yazılıp henüz aranmamış metin de kaybolmasın.
            onSelected: (role) => _setFilter(filter.withEmailPrefix(_search.text).withRole(role)),
          ),
          Expanded(
            child: AsyncValueView<PagedList<AppUser>>(
              value: ref.watch(userListControllerProvider),
              onRetry: () => ref.invalidate(userListControllerProvider),
              // Son kayıt filtreden çıkmış olsa bile sonraki sayfa varsa liste boş sayılmaz.
              isEmpty: (list) => list.items.isEmpty && !list.hasMore,
              empty: EmptyView(
                message: 'Kullanıcı bulunamadı.',
                icon: Icons.person_search_outlined,
                actionLabel: filter.isEmpty ? null : 'Filtreleri temizle',
                onAction: () => _setFilter(const UserFilter()),
              ),
              data: (list) => PagedListView(
                list: list,
                itemBuilder: (user) => UserTile(user: user),
                onLoadMore: ref.read(userListControllerProvider.notifier).loadMore,
                onRefresh: () => ref.refresh(userListControllerProvider.future).then((_) {}, onError: (_) {}),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
