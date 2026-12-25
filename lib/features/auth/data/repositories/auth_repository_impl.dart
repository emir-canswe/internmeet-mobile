import 'dart:async';

import '../../../../core/constants/app_role.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/stream_extensions.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/app_user_model.dart';

/// Kimlik doğrulama iş kuralları – docs/modules/authentication.md §6 (AUTH-R1..R7).
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  /// [signIn] ve [deleteAccount] sürerken pasif hesabın çıkışını onlar yapar; [watchCurrentUser] araya girmez.
  bool _handlingPassiveAccount = false;

  /// AUTH-R5: Auth oturumu + `users/{uid}` dokümanı birlikte dinlenir.
  @override
  Stream<AppUser?> watchCurrentUser() => _remote.watchUid().switchMap((uid) {
        if (uid == null) return Stream<AppUser?>.value(null);
        return _remote.watchUser(uid).transform(
              StreamTransformer<AppUserModel?, AppUser?>.fromHandlers(
                handleData: (user, sink) => sink.add(_activeOrSignedOut(user)),
                // Çıkış anında okuma izni kalktığı için gelen hata: oturum yok demektir.
                handleError: (_, _, sink) => sink.add(null),
              ),
            );
      });

  AppUser? _activeOrSignedOut(AppUserModel? user) {
    if (user == null || user.isActive) return user;
    if (!_handlingPassiveAccount) unawaited(signOut()); // admin hesabı kapattı
    return null;
  }

  @override
  Future<Result<AppUser>> signIn({required String email, required String password}) async {
    _handlingPassiveAccount = true;
    try {
      final uid = await _remote.signIn(_normalize(email), password);
      final user = await _remote.getUser(uid);
      // AUTH-R3
      if (user == null) return await _rejectSignIn('Kayıt tamamlanmamış. Lütfen yeniden kayıt olun.');
      if (!user.isActive) return await _rejectSignIn('Hesabınız pasifleştirilmiş.');
      // AUTH-R4: bilgi amaçlıdır; yazılamazsa giriş engellenmez.
      unawaited(_remote.updateLastLogin(uid).catchError((_) {}));
      return Success(user);
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    } finally {
      _handlingPassiveAccount = false;
    }
  }

  Future<Result<AppUser>> _rejectSignIn(String message) async {
    await _remote.signOut();
    return Error(AuthFailure(message));
  }

  @override
  Future<Result<AppUser>> signUp({
    required String fullName,
    required String email,
    required String password,
    required AppRole role,
  }) async {
    final normalizedEmail = _normalize(email);
    final String uid;
    try {
      uid = await _remote.createAccount(normalizedEmail, password);
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }

    final user = AppUserModel(
      uid: uid,
      email: normalizedEmail,
      fullName: fullName.trim(),
      role: role,
      isActive: true,
    );
    try {
      await _remote.createUser(user);
      return Success(user);
    } catch (_) {
      await _rollbackAccount();
      return const Error(ServerFailure('Kayıt tamamlanamadı. Lütfen tekrar deneyin.'));
    }
  }

  /// AUTH-R2: `users` yazılamadıysa Auth hesabı da silinir, yarım kayıt kalmaz.
  Future<void> _rollbackAccount() async {
    try {
      await _remote.deleteCurrentAccount();
    } catch (_) {
      await _remote.signOut();
    }
  }

  @override
  Future<Result<void>> signOut() => _guard(_remote.signOut);

  @override
  Future<Result<void>> sendPasswordReset(String email) =>
      _guard(() => _remote.sendPasswordReset(_normalize(email)));

  @override
  Future<Result<void>> changePassword({required String current, required String newPassword}) async {
    final failure = await _checkPassword(current);
    if (failure != null) return Error(failure);
    return _guard(() => _remote.updatePassword(newPassword));
  }

  /// AUTH-R7: şifre doğrulanır → `users.isActive = false` → Auth hesabı silinir.
  @override
  Future<Result<void>> deleteAccount({required String password}) async {
    final failure = await _checkPassword(password);
    if (failure != null) return Error(failure);

    _handlingPassiveAccount = true;
    try {
      final deactivated = await _guard(_remote.deactivateCurrentUser);
      if (deactivated is Error<void>) return deactivated;
      try {
        await _remote.deleteCurrentAccount();
        return const Success(null);
      } catch (_) {
        // Hesap artık pasif, giriş yapılamaz; yalnızca e-posta Firebase Auth'ta kayıtlı kaldı.
        await _guard(_remote.signOut);
        return const Error(ServerFailure('Hesabınız kapatıldı ancak giriş kaydınız silinemedi.'));
      }
    } finally {
      _handlingPassiveAccount = false;
    }
  }

  /// Şifre doğruysa null döner.
  Future<Failure?> _checkPassword(String password) async {
    try {
      await _remote.reauthenticate(password);
      return null;
    } catch (e) {
      return FirebaseErrorMapper.isWrongCredential(e)
          ? const AuthFailure('Mevcut şifreniz hatalı.')
          : FirebaseErrorMapper.map(e);
    }
  }

  Future<Result<void>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }

  /// AUTH-R6
  String _normalize(String email) => email.trim().toLowerCase();
}
