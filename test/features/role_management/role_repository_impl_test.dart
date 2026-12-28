import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/constants/permission.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/batch_writer.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/role_management/data/datasources/role_remote_data_source.dart';
import 'package:internmeet_mobile/features/role_management/data/repositories/role_repository_impl.dart';
import 'package:internmeet_mobile/features/role_management/domain/usecases/update_role_permission_use_case.dart';
import 'package:internmeet_mobile/features/user_management/data/datasources/audit_log_remote_data_source.dart';
import 'package:internmeet_mobile/features/user_management/data/repositories/audit_log_repository_impl.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/user_change_actor.dart';
import 'package:mocktail/mocktail.dart';

import 'fake_role_repository.dart';

class _MockRemote extends Mock implements RoleRemoteDataSource {}

class _MockAuditLogRemote extends Mock implements AuditLogRemoteDataSource {}

class _RecordingBatch implements BatchWriter {
  final writes = <String, Map<String, Object?>>{};
  int commits = 0;

  @override
  String set(String collectionPath, String? docId, Map<String, Object?> data, {bool merge = false}) {
    writes['$collectionPath/${docId ?? 'auto'}'] = data;
    return docId ?? 'auto';
  }

  @override
  void update(String collectionPath, String docId, Map<String, Object?> data) =>
      writes['$collectionPath/$docId'] = data;

  @override
  void delete(String collectionPath, String docId) => fail('Rol silinmez (ROLE-R4).');

  @override
  Future<void> commit() async => commits++;
}

void main() {
  const actor = UserChangeActor(id: 'a1', role: AppRole.admin);
  Failure? failureOf<T>(Result<T> result) => result.when(success: (_) => null, failure: (failure) => failure);

  group('Yetki değiştirme', () {
    Future<Failure?> update(FakeRoleRepository repository, AppRole role, Permission permission, bool isGranted) async =>
        failureOf(await UpdateRolePermissionUseCase(repository)(UpdateRolePermissionParams(
          role: repository.roles[role]!,
          permission: permission,
          isGranted: isGranted,
          actor: actor,
        )));

    test('admin rolünden role.update ve user.update kaldırılamaz (T-ROLE-03, ROLE-R4)', () async {
      final repository = FakeRoleRepository();
      expect(await update(repository, AppRole.admin, Permission.roleUpdate, false), isA<ValidationFailure>());
      expect(await update(repository, AppRole.admin, Permission.userUpdate, false), isA<ValidationFailure>());
      expect(repository.writes, 0);
    });

    test('diğer yetkiler kaldırılıp yeniden verilebilir (FR-ADM-04)', () async {
      final repository = FakeRoleRepository();
      expect(await update(repository, AppRole.student, Permission.savedCreate, false), isNull);
      expect(repository.roles[AppRole.student]!.permissions, isNot(contains(Permission.savedCreate)));
      expect(await update(repository, AppRole.student, Permission.savedCreate, true), isNull);
      expect(repository.roles[AppRole.student]!.permissions, contains(Permission.savedCreate));
    });

    test('yetki ve işlem kaydı aynı batch\'te yazılır (ROLE-R5)', () async {
      final batch = _RecordingBatch();
      final repository =
          RoleRepositoryImpl(_MockRemote(), AuditLogRepositoryImpl(_MockAuditLogRemote()), () => batch);
      await repository.setPermission(sampleRole(AppRole.student), Permission.savedCreate,
          isGranted: false, actor: actor);
      expect(batch.commits, 1);
      expect(batch.writes.keys, ['roles/student', 'audit_logs/auto']);
      expect(batch.writes['roles/student']!['permissionIds'], FieldValue.arrayRemove(['saved.create']));
      expect(batch.writes['audit_logs/auto'], allOf(
        containsPair('action', 'role.permission_changed'),
        containsPair('targetType', 'role'),
        containsPair('targetId', 'student'),
        containsPair('details', {'roleName': 'Öğrenci', 'permissionId': 'saved.create', 'isGranted': false}),
      ));
    });
  });

  group('Okuma', () {
    test('tanınmayan yetki atlanır; rol kaydı yoksa null', () async {
      final remote = _MockRemote();
      final repository =
          RoleRepositoryImpl(remote, AuditLogRepositoryImpl(_MockAuditLogRemote()), _RecordingBatch.new);
      when(() => remote.watchRole('student')).thenAnswer((_) => Stream.fromIterable([
            null,
            (id: 'student', data: <String, dynamic>{
              'name': 'Öğrenci', 'description': 'd', 'permissionIds': ['cv.read', 'gelecek.yetki'],
            }),
          ]));
      final roles = await repository.watchRole(AppRole.student).toList();
      expect(roles.first, isNull);
      expect(roles.last!.permissions, {Permission.cvRead});
    });
  });
}
