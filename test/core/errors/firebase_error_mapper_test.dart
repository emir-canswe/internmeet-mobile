import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/errors/firebase_error_mapper.dart';

/// docs/06 §1.6 hata tablosu (NFR-07): Firebase hataları kullanıcıya Türkçe ve doğru tipte gösterilir.
void main() {
  Failure auth(String code) => FirebaseErrorMapper.map(FirebaseAuthException(code: code));
  Failure store(String code) =>
      FirebaseErrorMapper.map(FirebaseException(plugin: 'cloud_firestore', code: code));

  test('hatalı şifre → "E-posta veya şifre hatalı." (T-AUTH-04)', () {
    for (final code in ['wrong-password', 'invalid-credential', 'user-not-found']) {
      final f = auth(code);
      expect(f, isA<AuthFailure>(), reason: code);
      expect(f.message, 'E-posta veya şifre hatalı.', reason: code);
    }
  });

  test('kayıtlı e-posta → AuthFailure', () {
    expect(auth('email-already-in-use').message, 'Bu e-posta adresi zaten kayıtlı.');
  });

  test('zayıf şifre ve geçersiz e-posta → ValidationFailure', () {
    expect(auth('weak-password'), isA<ValidationFailure>());
    expect(auth('invalid-email'), isA<ValidationFailure>());
  });

  test('pasif hesap → AuthFailure', () {
    expect(auth('user-disabled').message, 'Hesabınız pasifleştirilmiş.');
  });

  test('bağlantı hataları → NetworkFailure', () {
    expect(auth('network-request-failed'), isA<NetworkFailure>());
    expect(store('unavailable'), isA<NetworkFailure>());
  });

  test('Security Rules reddi → PermissionFailure', () {
    expect(store('permission-denied'), isA<PermissionFailure>());
  });

  test('olmayan kayıt → NotFoundFailure', () {
    expect(store('not-found'), isA<NotFoundFailure>());
  });

  test('bilinmeyen kod ve sıradan exception → ServerFailure', () {
    expect(store('bilinmeyen-kod'), isA<ServerFailure>());
    expect(FirebaseErrorMapper.map(Exception('x')), isA<ServerFailure>());
  });

  test('zaten Failure olan hata değiştirilmeden döner', () {
    const f = ValidationFailure('Bitiş tarihi başlangıçtan önce olamaz.');
    expect(FirebaseErrorMapper.map(f), same(f));
  });
}
