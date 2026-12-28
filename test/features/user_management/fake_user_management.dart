import 'dart:async';

import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/batch_writer.dart';
import 'package:internmeet_mobile/core/utils/list_page.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/auth/domain/entities/app_user.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/audit_action.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/audit_log.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/user_change_actor.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/user_filter.dart';
import 'package:internmeet_mobile/features/user_management/domain/repositories/audit_log_repository.dart';
import 'package:internmeet_mobile/features/user_management/domain/repositories/user_admin_repository.dart';

AppUser sampleUser(String uid, AppRole role, {String? name, bool isActive = true}) =>
    AppUser(uid: uid, email: '$uid@test.com', fullName: name ?? 'Kullanıcı $uid', role: role, isActive: isActive);

AuditLog sampleLog(AuditAction action, {String id = 'l1', Map<String, Object?> details = const {}}) => AuditLog(
      id: id,
      actorId: 'a1',
      actorRole: AppRole.admin,
      action: action,
      targetId: 'hedef-$id',
      details: details,
      createdAt: DateTime(2026, 12, 28, 14, 30),
    );

/// Bellekteki kullanıcı listesi; [writes] yapılan değişiklik sayısıdır.
class FakeUserAdminRepository implements UserAdminRepository {
  FakeUserAdminRepository(List<AppUser> users) : users = [...users];

  final List<AppUser> users;
  int writes = 0;
  Failure? nextFailure;

  Result<T> _result<T>(T Function() read) =>
      nextFailure == null ? Success(read()) : Error(nextFailure!);

  @override
  Future<Result<ListPage<AppUser>>> search(UserFilter filter, {Object? cursor}) async => _result(() {
        final found = users
            .where((user) =>
                user.email.startsWith(filter.emailPrefix) && (filter.role == null || user.role == filter.role))
            .toList();
        final start = cursor as int? ?? 0;
        final end = start + 20;
        return ListPage(found.skip(start).take(20).toList(), nextCursor: end < found.length ? end : null);
      });

  @override
  Future<Result<AppUser>> getById(String userId) async {
    final found = users.where((user) => user.uid == userId).firstOrNull;
    return found == null ? const Error(NotFoundFailure()) : _result(() => found);
  }

  @override
  Future<Result<int>> countActiveAdmins() async =>
      _result(() => users.where((user) => user.role == AppRole.admin && user.isActive).length);

  @override
  Future<Result<void>> changeRole(AppUser user, AppRole newRole, UserChangeActor actor) async =>
      _result(() => _replace(user.copyWith(role: newRole)));

  @override
  Future<Result<void>> setActive(AppUser user, {required bool isActive, required UserChangeActor actor}) async =>
      _result(() => _replace(user.copyWith(isActive: isActive)));

  void _replace(AppUser changed) {
    writes++;
    users[users.indexWhere((user) => user.uid == changed.uid)] = changed;
  }
}

class FakeAuditLogRepository implements AuditLogRepository {
  final logs = <AuditLog>[];

  @override
  void addToBatch(WriteOperations batch, AuditLog log) => logs.add(log);

  @override
  Stream<List<AuditLog>> watch({AuditAction? action, required int limit}) =>
      Stream.value(logs.where((log) => action == null || log.action == action).take(limit).toList());
}
