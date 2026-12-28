import '../entities/role_definition.dart';
import '../repositories/role_repository.dart';

/// Bütün roller ve yetkileri, canlı (FR-ADM-04).
class WatchRolesUseCase {
  const WatchRolesUseCase(this._repository);
  final RoleRepository _repository;

  Stream<List<RoleDefinition>> call() => _repository.watchRoles();
}
