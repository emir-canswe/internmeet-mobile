import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../entities/user_change_actor.dart';
import '../repositories/user_admin_repository.dart';
import '../services/user_change_guard.dart';

class SetUserActiveParams {
  const SetUserActiveParams({required this.userId, required this.isActive, required this.actor});
  final String userId;
  final bool isActive;
  final UserChangeActor actor;
}

/// Hesabı pasifleştirir ya da yeniden aktifleştirir (FR-ADM-03, USR-R2, R3, R5).
/// Pasifleşen kullanıcının açık oturumunu `auth` modülü kapatır (AUTH-R5).
class SetUserActiveUseCase implements UseCase<AppUser, SetUserActiveParams> {
  SetUserActiveUseCase(this._repository) : _guard = UserChangeGuard(_repository);

  final UserAdminRepository _repository;
  final UserChangeGuard _guard;

  @override
  Future<Result<AppUser>> call(SetUserActiveParams params) async {
    final AppUser user;
    switch (await _guard.loadTarget(params.userId, actorId: params.actor.id)) {
      case Success(:final data):
        user = data;
      case Error(:final failure):
        return Error(failure);
    }
    if (user.isActive == params.isActive) return Success(user);

    if (!params.isActive) {
      if (await _guard.ensureAdminRemains(user) case final failure?) return Error(failure);
    }
    return (await _repository.setActive(user, isActive: params.isActive, actor: params.actor)).when(
      success: (_) => Success(user.copyWith(isActive: params.isActive)),
      failure: Error.new,
    );
  }
}
