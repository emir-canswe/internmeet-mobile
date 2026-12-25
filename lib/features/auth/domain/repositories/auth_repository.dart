import '../../../../core/constants/app_role.dart';
import '../../../../core/utils/result.dart';
import '../entities/app_user.dart';

/// Kimlik doğrulama işlemlerinin sözleşmesi. Firebase'i bilmez; gerçek kod `data/` katmanındadır.
abstract interface class AuthRepository {
  /// Oturum yoksa (veya hesap pasifse) null yayınlar.
  Stream<AppUser?> watchCurrentUser();

  Future<Result<AppUser>> signIn({required String email, required String password});

  Future<Result<AppUser>> signUp({
    required String fullName,
    required String email,
    required String password,
    required AppRole role,
  });

  Future<Result<void>> signOut();

  Future<Result<void>> sendPasswordReset(String email);

  Future<Result<void>> changePassword({required String current, required String newPassword});

  /// Yeniden kimlik doğrulama için mevcut şifre istenir (AUTH-R7).
  Future<Result<void>> deleteAccount({required String password});
}
