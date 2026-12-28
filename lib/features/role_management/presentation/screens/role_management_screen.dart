import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/app_tab_bar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/role_definition.dart';
import '../providers/role_action_controller.dart';
import '../providers/role_providers.dart';
import '../widgets/permission_matrix_table.dart';

/// S26 – Rol ve Yetki Yönetimi (FR-ADM-04). Rol silme butonu yoktur; bütün roller sistem rolüdür (ROLE-R4).
class RoleManagementScreen extends ConsumerWidget {
  const RoleManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: AppRole.assignable.length,
      child: AppScaffold(
        title: 'Roller ve Yetkiler',
        body: Column(
          children: [
            AppTabBar(isScrollable: true, labels: [for (final role in AppRole.assignable) role.displayName]),
            Expanded(
              child: AsyncValueView<List<RoleDefinition>>(
                value: ref.watch(rolesProvider),
                onRetry: () => ref.invalidate(rolesProvider),
                data: (roles) => TabBarView(
                  children: [
                    for (final role in AppRole.assignable)
                      _RoleTab(definition: roles.where((item) => item.role == role).firstOrNull),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleTab extends ConsumerWidget {
  const _RoleTab({required this.definition});

  final RoleDefinition? definition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = definition;
    if (role == null) {
      return const EmptyView(message: 'Bu rolün tanımı henüz yüklenmemiş.', icon: Icons.admin_panel_settings_outlined);
    }
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isSaving = ref.watch(roleActionControllerProvider);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(role.name, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSpacing.xs),
              Text(role.description, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
              const SizedBox(height: AppSpacing.lg),
              PermissionMatrixTable(
                role: role,
                descriptions: ref.watch(permissionDescriptionsProvider).value ?? const {},
                onChanged: isSaving
                    ? null
                    : (permission, isGranted) async {
                        final failure = await ref
                            .read(roleActionControllerProvider.notifier)
                            .setPermission(role, permission, isGranted: isGranted);
                        if (!context.mounted) return;
                        showAppSnackBar(
                          context,
                          failure?.message ?? (isGranted ? 'Yetki verildi.' : 'Yetki kaldırıldı.'),
                          isError: failure != null,
                        );
                      },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Yetkiler hangi sayfa ve butonların görüneceğini belirler. Veriyi asıl koruyan Firestore güvenlik '
          'kurallarıdır; burada verilen bir yetki o kuralları genişletmez.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
