import '../entities/permission_definition.dart';
import '../repositories/role_repository.dart';

/// Yetkilerin açıklamaları; tabloda kutuya uzun basınca görünür.
class WatchPermissionsUseCase {
  const WatchPermissionsUseCase(this._repository);
  final RoleRepository _repository;

  Stream<List<PermissionDefinition>> call() => _repository.watchPermissions();
}
