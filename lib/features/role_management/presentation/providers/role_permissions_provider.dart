import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/permission.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/session/session.dart';
import 'role_providers.dart';

/// Giriş yapan kullanıcının rolüne admin'in verdiği yetkiler, canlı (ROLE-R1).
final _rolePermissionsStreamProvider = StreamProvider.autoDispose.family<Set<Permission>?, AppRole>(
    (ref, role) => ref.watch(watchRolePermissionsUseCaseProvider)(role));

/// Yetkiler henüz gelmediyse, okunamazsa ya da rol tanımı yüklenmemişse kod içi varsayılanlar (ROLE-R3).
final rolePermissionsProvider = Provider<Set<Permission>>((ref) {
  final session = ref.watch(sessionProvider);
  final defaults = DefaultPermissions.of(session.role);
  // Misafirin veritabanında rol kaydı yoktur (docs/06 §2).
  if (!session.isLoggedIn) return defaults;
  return ref.watch(_rolePermissionsStreamProvider(session.role)).value ?? defaults;
});

/// `main.dart` bunu [permissionServiceProvider]'a bağlar; core, bu modülü tanımak zorunda kalmaz (ROLE-R2).
PermissionService permissionServiceFromRoles(Ref ref) =>
    RolePermissionService(ref.watch(rolePermissionsProvider));
