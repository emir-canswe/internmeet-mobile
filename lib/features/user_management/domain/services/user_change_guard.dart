import '../../../../core/constants/app_role.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../repositories/user_admin_repository.dart';

/// Rol değiştirme ve pasifleştirmenin ortak kontrolleri (USR-R3, USR-R5).
class UserChangeGuard {
  const UserChangeGuard(this._repository);

  final UserAdminRepository _repository;

  /// Kullanıcının güncel halini getirir; listedeki kopya eskimiş olabilir. Admin kendini değiştiremez (USR-R3).
  Future<Result<AppUser>> loadTarget(String userId, {required String actorId}) async {
    if (userId == actorId) {
      return const Error(ValidationFailure('Kendi rolünüzü ve hesap durumunuzu değiştiremezsiniz.'));
    }
    return _repository.getById(userId);
  }

  /// [user] adminliğini kaybedecekse çağrılır; geriye aktif admin kalmayacaksa hata döner (USR-R5).
  Future<Failure?> ensureAdminRemains(AppUser user) async {
    if (user.role != AppRole.admin || !user.isActive) return null;
    return (await _repository.countActiveAdmins()).when(
      success: (count) => count > 1 ? null : const ValidationFailure('Sistemde en az bir aktif admin kalmalı.'),
      failure: (failure) => failure,
    );
  }
}
