import 'package:firebase_auth/firebase_auth.dart';

import 'failure.dart';

/// Firebase hata kodlarını kullanıcı dostu Türkçe [Failure]'lara çevirir.
/// Tablo: docs/06-authentication-authorization.md §1.6 (NFR-07).
/// Yalnızca data katmanından çağrılır.
class FirebaseErrorMapper {
  const FirebaseErrorMapper._();

  static const _wrongCredentialCodes = {'invalid-credential', 'wrong-password', 'user-not-found'};

  /// Şifre hatalı mı? Ayarlar'da e-posta sorulmadığı için orada farklı bir mesaj gösterilir.
  static bool isWrongCredential(Object error) =>
      error is FirebaseAuthException && _wrongCredentialCodes.contains(error.code);

  static Failure map(Object error) {
    if (error is Failure) return error;
    if (error is FirebaseAuthException) return _fromCode(error.code);
    if (error is FirebaseException) return _fromCode(error.code);
    return const ServerFailure();
  }

  static Failure _fromCode(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return const AuthFailure('E-posta veya şifre hatalı.');
      case 'email-already-in-use':
        return const AuthFailure('Bu e-posta adresi zaten kayıtlı.');
      case 'weak-password':
        return const ValidationFailure('Şifre en az 8 karakter, harf ve rakam içermelidir.');
      case 'invalid-email':
        return const ValidationFailure('Geçerli bir e-posta adresi girin.');
      case 'user-disabled':
        return const AuthFailure('Hesabınız pasifleştirilmiş.');
      case 'too-many-requests':
        return const AuthFailure('Çok fazla deneme yapıldı. Lütfen biraz sonra tekrar deneyin.');
      case 'requires-recent-login':
        return const AuthFailure('Bu işlem için tekrar giriş yapmanız gerekiyor.');
      case 'network-request-failed':
      case 'unavailable':
        return const NetworkFailure('İnternet bağlantınızı kontrol edin.');
      case 'permission-denied':
        return const PermissionFailure();
      case 'not-found':
        return const NotFoundFailure();
      default:
        return const ServerFailure();
    }
  }
}
