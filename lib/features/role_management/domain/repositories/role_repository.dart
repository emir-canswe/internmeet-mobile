import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/permission.dart';
import '../../../../core/utils/result.dart';
import '../../../user_management/domain/entities/user_change_actor.dart';
import '../entities/permission_definition.dart';
import '../entities/role_definition.dart';

/// Rol ve yetki tanımları – docs/modules/role-management.md.
abstract interface class RoleRepository {
  Stream<List<RoleDefinition>> watchRoles();

  /// Rol tanımı henüz yüklenmemişse null.
  Stream<RoleDefinition?> watchRole(AppRole role);

  Stream<List<PermissionDefinition>> watchPermissions();

  /// Yetki ve işlem kaydı aynı anda yazılır (ROLE-R5).
  Future<Result<void>> setPermission(
    RoleDefinition role,
    Permission permission, {
    required bool isGranted,
    required UserChangeActor actor,
  });
}
