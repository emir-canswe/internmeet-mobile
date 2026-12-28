import 'dart:async';

import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/constants/permission.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/services/permission_service.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/role_management/domain/entities/permission_definition.dart';
import 'package:internmeet_mobile/features/role_management/domain/entities/role_definition.dart';
import 'package:internmeet_mobile/features/role_management/domain/repositories/role_repository.dart';
import 'package:internmeet_mobile/features/user_management/domain/entities/user_change_actor.dart';

RoleDefinition sampleRole(AppRole role, {Set<Permission>? permissions}) => RoleDefinition(
      role: role,
      name: role.displayName,
      description: '${role.displayName} açıklaması',
      permissions: permissions ?? DefaultPermissions.of(role),
    );

/// Bellekteki roller; her değişiklik dinleyenlere anında gider.
class FakeRoleRepository implements RoleRepository {
  FakeRoleRepository([Iterable<AppRole> roles = AppRole.assignable])
      : roles = {for (final role in roles) role: sampleRole(role)};

  final Map<AppRole, RoleDefinition> roles;
  final _changes = StreamController<void>.broadcast();
  int writes = 0;
  Failure? readFailure;
  Failure? writeFailure;

  Stream<T> _live<T>(T Function() read) async* {
    if (readFailure != null) throw readFailure!;
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  @override
  Stream<List<RoleDefinition>> watchRoles() => _live(() => roles.values.toList());

  @override
  Stream<RoleDefinition?> watchRole(AppRole role) => _live(() => roles[role]);

  @override
  Stream<List<PermissionDefinition>> watchPermissions() => Stream.value(const [
        PermissionDefinition(permission: Permission.savedCreate, description: 'İlan kaydetme'),
      ]);

  @override
  Future<Result<void>> setPermission(
    RoleDefinition role,
    Permission permission, {
    required bool isGranted,
    required UserChangeActor actor,
  }) async {
    if (writeFailure != null) return Error(writeFailure!);
    writes++;
    roles[role.role] = sampleRole(role.role, permissions: {
      ...role.permissions.where((item) => item != permission),
      if (isGranted) permission,
    });
    _changes.add(null);
    return const Success(null);
  }
}
