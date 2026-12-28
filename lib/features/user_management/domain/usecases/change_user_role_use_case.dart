import '../../../../core/constants/app_role.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../entities/user_change_actor.dart';
import '../repositories/user_admin_repository.dart';
import '../services/user_change_guard.dart';

class ChangeUserRoleParams {
  const ChangeUserRoleParams({required this.userId, required this.newRole, required this.actor});
  final String userId;
  final AppRole newRole;
  final UserChangeActor actor;
}

/// Kullanıcının rolünü değiştirir (FR-ADM-02, USR-R1, R3, R5). Kullanıcının yeni halini döner.
class ChangeUserRoleUseCase implements UseCase<AppUser, ChangeUserRoleParams> {
  ChangeUserRoleUseCase(this._repository) : _guard = UserChangeGuard(_repository);

  final UserAdminRepository _repository;
  final UserChangeGuard _guard;

  @override
  Future<Result<AppUser>> call(ChangeUserRoleParams params) async {
    final newRole = params.newRole;
    // Misafir, giriş yapmamış ziyaretçidir; hesaba verilemez.
    if (!AppRole.assignable.contains(newRole)) return const Error(ValidationFailure('Bu rol atanamaz.'));

    final AppUser user;
    switch (await _guard.loadTarget(params.userId, actorId: params.actor.id)) {
      case Success(:final data):
        user = data;
      case Error(:final failure):
        return Error(failure);
    }
    // Rol bu arada zaten değiştirilmişse ikinci bir işlem kaydı yazılmaz.
    if (user.role == newRole) return Success(user);

    if (await _guard.ensureAdminRemains(user) case final failure?) return Error(failure);
    return (await _repository.changeRole(user, newRole, params.actor)).when(
      success: (_) => Success(user.copyWith(role: newRole)),
      failure: Error.new,
    );
  }
}
