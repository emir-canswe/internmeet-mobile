import '../../../../core/constants/permission.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../user_management/domain/entities/user_change_actor.dart';
import '../entities/role_definition.dart';
import '../repositories/role_repository.dart';

class UpdateRolePermissionParams {
  const UpdateRolePermissionParams({
    required this.role,
    required this.permission,
    required this.isGranted,
    required this.actor,
  });
  final RoleDefinition role;
  final Permission permission;
  final bool isGranted;
  final UserChangeActor actor;
}

/// Role yetki verir ya da yetkiyi kaldırır (FR-ADM-04, ROLE-R4, ROLE-R5).
class UpdateRolePermissionUseCase implements UseCase<void, UpdateRolePermissionParams> {
  const UpdateRolePermissionUseCase(this._repository);
  final RoleRepository _repository;

  @override
  Future<Result<void>> call(UpdateRolePermissionParams params) async {
    if (!params.isGranted && RoleDefinition.isLocked(params.role.role, params.permission)) {
      return const Error(ValidationFailure('Bu yetki admin rolünden kaldırılamaz.'));
    }
    return _repository.setPermission(
      params.role,
      params.permission,
      isGranted: params.isGranted,
      actor: params.actor,
    );
  }
}
