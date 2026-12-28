import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:internmeet_mobile/features/auth/data/models/app_user_model.dart';
import 'package:internmeet_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements AuthRemoteDataSource {}

const _student = AppUserModel(
  uid: 'u1', email: 'ali@test.com', fullName: 'Ali Veli', role: AppRole.student, isActive: true);
const _passive = AppUserModel(
  uid: 'u1', email: 'ali@test.com', fullName: 'Ali Veli', role: AppRole.student, isActive: false);

/// İş kuralları: authentication.md §6 (AUTH-R1..R7).
void main() {
  late _MockRemote remote;
  late AuthRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(_student));

  setUp(() {
    remote = _MockRemote();
    repository = AuthRepositoryImpl(remote);
    when(() => remote.signOut()).thenAnswer((_) async {});
    when(() => remote.updateLastLogin(any())).thenAnswer((_) async {});
    when(() => remote.deleteCurrentAccount()).thenAnswer((_) async {});
  });

  Failure? failureOf(Result<Object?> r) => r.when(success: (_) => null, failure: (f) => f);

  group('Kayıt', () {
    Future<Result<Object?>> signUp() => repository.signUp(
        fullName: ' Ali Veli ', email: ' Ali@Test.com ', password: 'abcdefg1', role: AppRole.company);

    test('users dokümanı doğru rol ve düzeltilmiş e-postayla yazılır (T-AUTH-01, AUTH-R6)', () async {
      when(() => remote.createAccount(any(), any())).thenAnswer((_) async => 'u9');
      when(() => remote.createUser(any())).thenAnswer((_) async {});

      expect(failureOf(await signUp()), isNull);

      verify(() => remote.createAccount('ali@test.com', 'abcdefg1')).called(1);
      final saved = verify(() => remote.createUser(captureAny())).captured.single as AppUserModel;
      expect(
        saved,
        const AppUserModel(
            uid: 'u9', email: 'ali@test.com', fullName: 'Ali Veli', role: AppRole.company, isActive: true),
      );
      verifyNever(() => remote.deleteCurrentAccount());
    });

    test('users yazılamazsa Auth hesabı silinir, ServerFailure döner (T-AUTH-02)', () async {
      when(() => remote.createAccount(any(), any())).thenAnswer((_) async => 'u9');
      when(() => remote.createUser(any())).thenThrow(TimeoutException('yok'));

      expect(failureOf(await signUp()), isA<ServerFailure>());
      verify(() => remote.deleteCurrentAccount()).called(1);
    });

    test('kayıtlı e-posta → anlaşılır mesaj, users\'a dokunulmaz', () async {
      when(() => remote.createAccount(any(), any()))
          .thenThrow(FirebaseAuthException(code: 'email-already-in-use'));

      expect(failureOf(await signUp())?.message, 'Bu e-posta adresi zaten kayıtlı.');
      verifyNever(() => remote.createUser(any()));
    });
  });

  group('Giriş', () {
    Future<Result<Object?>> signIn() => repository.signIn(email: 'ALI@test.com', password: 'x');
    setUp(() => when(() => remote.signIn(any(), any())).thenAnswer((_) async => 'u1'));

    test('aktif kullanıcı girer, son giriş zamanı yazılır (AUTH-R4)', () async {
      when(() => remote.getUser('u1')).thenAnswer((_) async => _student);
      expect(failureOf(await signIn()), isNull);
      verify(() => remote.signIn('ali@test.com', 'x')).called(1);
      verify(() => remote.updateLastLogin('u1')).called(1);
      verifyNever(() => remote.signOut());
    });

    test('son giriş zamanı yazılamasa da giriş yapılır', () async {
      when(() => remote.getUser('u1')).thenAnswer((_) async => _student);
      when(() => remote.updateLastLogin(any())).thenAnswer((_) async => throw Exception('yok'));
      expect(failureOf(await signIn()), isNull);
    });

    test('pasif kullanıcı çıkarılır ve sebebi söylenir (T-AUTH-03)', () async {
      when(() => remote.getUser('u1')).thenAnswer((_) async => _passive);
      expect(failureOf(await signIn()), const AuthFailure('Hesabınız pasifleştirilmiş.'));
      verify(() => remote.signOut()).called(1);
    });

    test('users dokümanı yoksa giriş reddedilir (AUTH-R3)', () async {
      when(() => remote.getUser('u1')).thenAnswer((_) async => null);
      expect(failureOf(await signIn()), isA<AuthFailure>());
      verify(() => remote.signOut()).called(1);
    });

    test('hatalı şifre → "E-posta veya şifre hatalı." (T-AUTH-04)', () async {
      when(() => remote.signIn(any(), any())).thenThrow(FirebaseAuthException(code: 'invalid-credential'));
      expect(failureOf(await signIn())?.message, 'E-posta veya şifre hatalı.');
    });
  });

  group('Şifre değiştirme (FR-SET-02)', () {
    Future<Result<Object?>> change() => repository.changePassword(current: 'eski1234', newPassword: 'yeni1234');

    test('önce mevcut şifre doğrulanır, sonra yenisi yazılır', () async {
      when(() => remote.reauthenticate(any())).thenAnswer((_) async {});
      when(() => remote.updatePassword(any())).thenAnswer((_) async {});
      expect(failureOf(await change()), isNull);
      verifyInOrder([() => remote.reauthenticate('eski1234'), () => remote.updatePassword('yeni1234')]);
    });

    test('mevcut şifre hatalıysa şifre değişmez (T-AUTH-09)', () async {
      when(() => remote.reauthenticate(any())).thenThrow(FirebaseAuthException(code: 'invalid-credential'));
      expect(failureOf(await change()), const AuthFailure('Mevcut şifreniz hatalı.'));
      verifyNever(() => remote.updatePassword(any()));
    });
  });

  group('Hesap silme (FR-SET-03, AUTH-R7)', () {
    Future<Result<Object?>> delete() => repository.deleteAccount(password: 'eski1234');
    setUp(() {
      when(() => remote.reauthenticate(any())).thenAnswer((_) async {});
      when(() => remote.deactivateCurrentUser()).thenAnswer((_) async {});
    });

    test('sıra: şifre → pasifleştir → Auth hesabını sil (T-AUTH-10)', () async {
      expect(failureOf(await delete()), isNull);
      verifyInOrder([
        () => remote.reauthenticate('eski1234'),
        () => remote.deactivateCurrentUser(),
        () => remote.deleteCurrentAccount(),
      ]);
    });

    test('şifre hatalıysa hiçbir şey silinmez', () async {
      when(() => remote.reauthenticate(any())).thenThrow(FirebaseAuthException(code: 'wrong-password'));
      expect(failureOf(await delete()), const AuthFailure('Mevcut şifreniz hatalı.'));
      verifyNever(() => remote.deactivateCurrentUser());
      verifyNever(() => remote.deleteCurrentAccount());
    });

    test('pasifleştirilemezse Auth hesabı silinmez', () async {
      when(() => remote.deactivateCurrentUser())
          .thenThrow(FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'));
      expect(failureOf(await delete()), isA<NetworkFailure>());
      verifyNever(() => remote.deleteCurrentAccount());
    });

    test('Auth hesabı silinemezse oturum kapatılır ve durum söylenir', () async {
      when(() => remote.deleteCurrentAccount()).thenThrow(FirebaseAuthException(code: 'network-request-failed'));
      expect(failureOf(await delete()), isA<ServerFailure>());
      verify(() => remote.signOut()).called(1);
    });

    test('pasifleşme bildirimi gelince oturum, hesap silinmeden kapatılmaz', () async {
      final docs = StreamController<AppUserModel?>();
      when(() => remote.watchUid()).thenAnswer((_) => Stream.value('u1'));
      when(() => remote.watchUser('u1')).thenAnswer((_) => docs.stream);
      final sub = repository.watchCurrentUser().listen((_) {});
      addTearDown(sub.cancel);
      when(() => remote.deactivateCurrentUser()).thenAnswer((_) async {
        docs.add(_passive);
        await pumpEventQueue();
      });
      expect(failureOf(await delete()), isNull);
      verify(() => remote.deleteCurrentAccount()).called(1);
      verifyNever(() => remote.signOut());
    });
  });

  group('Oturumu dinleme (AUTH-R5)', () {
    late StreamController<String?> uids;
    late StreamController<AppUserModel?> docs;
    late List<Object?> events;

    setUp(() {
      uids = StreamController();
      docs = StreamController();
      events = [];
      when(() => remote.watchUid()).thenAnswer((_) => uids.stream);
      when(() => remote.watchUser('u1')).thenAnswer((_) => docs.stream);
      final sub = repository.watchCurrentUser().listen(events.add);
      addTearDown(sub.cancel);
    });

    test('oturum yok → null, giriş → kullanıcı, çıkış → null', () async {
      uids.add(null);
      await pumpEventQueue();
      uids.add('u1');
      await pumpEventQueue();
      docs.add(_student);
      await pumpEventQueue();
      uids.add(null);
      await pumpEventQueue();
      expect(events, [null, _student, null]);
    });

    test('hesap pasifleştirilince otomatik çıkış yapılır', () async {
      uids.add('u1');
      await pumpEventQueue();
      docs
        ..add(_student)
        ..add(_passive);
      await pumpEventQueue();
      expect(events, [_student, null]);
      verify(() => remote.signOut()).called(1);
    });

    test('okuma izni kalkarsa hata yerine "oturum yok" yayınlanır', () async {
      uids.add('u1');
      await pumpEventQueue();
      docs.addError(FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'));
      await pumpEventQueue();
      expect(events, [null]);
    });
  });

  test('model: Firestore alanları doğru okunur ve yazılır', () {
    final user = AppUserModel.fromFirestore('u1', const {
      'email': 'a@b.co', 'fullName': 'A B', 'role': 'career_center', 'isActive': true, 'companyId': 'c1',
    });
    expect(user.role, AppRole.careerCenter);
    expect(user.companyId, 'c1');
    expect(AppUserModel.fromFirestore('u1', const {}).isActive, isFalse);

    final data = _student.toFirestore();
    expect(data.keys, unorderedEquals(['uid', 'email', 'fullName', 'role', 'isActive', 'createdAt', 'updatedAt']));
    expect(data['role'], 'student');
    expect(data['createdAt'], isA<FieldValue>());
  });
}
