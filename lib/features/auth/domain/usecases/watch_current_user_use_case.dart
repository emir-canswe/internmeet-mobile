import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Oturumu sürekli dinler: giriş, çıkış, rol değişikliği ve pasifleştirme anında yansır (FR-AUTH-05).
class WatchCurrentUserUseCase {
  const WatchCurrentUserUseCase(this._repository);
  final AuthRepository _repository;

  Stream<AppUser?> call() => _repository.watchCurrentUser();
}
