import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/batch_writer.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/user_management/data/datasources/audit_log_remote_data_source.dart';
import 'package:internmeet_mobile/features/user_management/data/datasources/user_admin_remote_data_source.dart';
import 'package:internmeet_mobile/features/user_management/data/repositories/audit_log_repository_impl.dart';
import 'package:internmeet_mobile/features/user_management/data/repositories/user_admin_repository_impl.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/audit_action.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/user_change_actor.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/user_filter.dart';
import 'package:mocktail/mocktail.dart';

import '../fake_user_management.dart';

class _MockUserRemote extends Mock implements UserAdminRemoteDataSource {}

class _MockAuditLogRemote extends Mock implements AuditLogRemoteDataSource {}

/// Yazılanları saklar; [commits] bütün işlemlerin tek seferde gönderildiğini gösterir.
class _RecordingBatch implements BatchWriter {
  final writes = <String, Map<String, Object?>>{};
  int commits = 0;
  Object? commitError;

  @override
  String set(String collectionPath, String? docId, Map<String, Object?> data, {bool merge = false}) {
    final id = docId ?? 'auto';
    writes['$collectionPath/$id'] = data;
    return id;
  }

  @override
  void update(String collectionPath, String docId, Map<String, Object?> data) =>
      writes['$collectionPath/$docId'] = data;

  @override
  void delete(String collectionPath, String docId) => fail('Bu modül kayıt silmez.');

  @override
  Future<void> commit() async {
    if (commitError != null) throw commitError!;
    commits++;
  }
}

void main() {
  const actor = UserChangeActor(id: 'a1', role: AppRole.admin);
  final student = sampleUser('s1', AppRole.student, name: 'Ece Su');
  late _MockUserRemote remote;
  late _MockAuditLogRemote logRemote;
  late _RecordingBatch batch;
  late UserAdminRepositoryImpl repository;
  setUp(() {
    remote = _MockUserRemote();
    logRemote = _MockAuditLogRemote();
    batch = _RecordingBatch();
    repository = UserAdminRepositoryImpl(remote, AuditLogRepositoryImpl(logRemote), () => batch);
  });

  Failure? failureOf<T>(Result<T> result) => result.when(success: (_) => null, failure: (failure) => failure);

  test('rol değişikliği işlem kaydı ile aynı batch\'te yazılır (T-USR-03, USR-R1)', () async {
    expect(failureOf(await repository.changeRole(student, AppRole.careerCenter, actor)), isNull);
    expect(batch.commits, 1);
    expect(batch.writes.keys, ['users/s1', 'audit_logs/auto']);
    // Yalnızca rol değişir; şirket bağlantısı gibi alanlara dokunulmaz (USR-R4).
    expect(batch.writes['users/s1']!.keys, ['role', 'updatedAt']);
    expect(batch.writes['users/s1'], containsPair('role', 'career_center'));
    expect(batch.writes['audit_logs/auto'], allOf(
      containsPair('action', 'user.role_changed'),
      containsPair('actorId', 'a1'),
      containsPair('actorRole', 'admin'),
      containsPair('targetType', 'user'),
      containsPair('targetId', 's1'),
      containsPair('details', {'userName': 'Ece Su', 'oldRole': 'student', 'newRole': 'career_center'}),
    ));
  });

  test('pasifleştirme ve aktifleştirme kendi işlem türüyle yazılır (USR-R2)', () async {
    await repository.setActive(student, isActive: false, actor: actor);
    expect(batch.writes['users/s1'], containsPair('isActive', false));
    expect(batch.writes['audit_logs/auto'], containsPair('action', 'user.deactivated'));
    await repository.setActive(student, isActive: true, actor: actor);
    expect(batch.writes['users/s1'], containsPair('isActive', true));
    expect(batch.writes['audit_logs/auto'], containsPair('action', 'user.activated'));
  });

  test('yazma hatası Failure olur', () async {
    batch.commitError = FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');
    expect(failureOf(await repository.changeRole(student, AppRole.admin, actor)), isA<PermissionFailure>());
  });

  test('arama 20\'şer okur; boş arama önek göndermez (USR-R6)', () async {
    when(() => remote.fetchPage(
          emailPrefix: any(named: 'emailPrefix'),
          role: any(named: 'role'),
          cursor: any(named: 'cursor'),
          limit: any(named: 'limit'),
        )).thenAnswer((_) async => (
          documents: [
            (id: 's1', data: <String, dynamic>{
              'email': 'ece@test.com', 'fullName': 'Ece Su', 'role': 'student', 'isActive': false,
            }),
          ],
          cursor: 'c2',
        ));
    final page = (await repository.search(const UserFilter(emailPrefix: 'ece', role: AppRole.student), cursor: 'c1'))
        .when(success: (page) => page, failure: (failure) => fail(failure.message));
    expect(page.items.single.fullName, 'Ece Su');
    expect(page.items.single.isActive, isFalse);
    expect(page.nextCursor, 'c2');
    verify(() => remote.fetchPage(emailPrefix: 'ece', role: 'student', cursor: 'c1', limit: 20));
    await repository.search(const UserFilter());
    verify(() => remote.fetchPage(emailPrefix: null, role: null, cursor: null, limit: 20));
  });

  group('İşlem kayıtları', () {
    test('kayıtlar okunur, tanınmayan işlem türü atlanır', () async {
      final time = DateTime(2026, 12, 28);
      when(() => logRemote.watch(action: 'user.role_changed', limit: 20)).thenAnswer((_) => Stream.value([
            (id: 'l1', data: <String, dynamic>{
              'actorId': 'a1', 'actorRole': 'admin', 'action': 'user.role_changed', 'targetId': 's1',
              'details': {'userName': 'Ece Su', 'oldRole': 'student', 'newRole': 'career_center'},
              'createdAt': Timestamp.fromDate(time),
            }),
            (id: 'l2', data: <String, dynamic>{'action': 'gelecekteki.islem'}),
          ]));
      final logs = await AuditLogRepositoryImpl(logRemote)
          .watch(action: AuditAction.userRoleChanged, limit: 20)
          .first;
      expect(logs.single.targetName, 'Ece Su');
      expect(logs.single.description, 'Öğrenci → Kariyer Merkezi');
      expect(logs.single.createdAt, time);
    });

    test('okuma hatası Failure olur', () {
      when(() => logRemote.watch(action: null, limit: 20)).thenAnswer(
          (_) => Stream.error(FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied')));
      expect(AuditLogRepositoryImpl(logRemote).watch(limit: 20), emitsError(isA<PermissionFailure>()));
    });
  });
}
