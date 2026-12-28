import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/permission.dart';
import '../repositories/role_repository.dart';

/// Tek rolün yetkileri, canlı (ROLE-R1). Rol tanımı henüz yüklenmemişse null.
class WatchRolePermissionsUseCase {
  const WatchRolePermissionsUseCase(this._repository);
  final RoleRepository _repository;

  Stream<Set<Permission>?> call(AppRole role) => _repository.watchRole(role).map((role) => role?.permissions);
}
