import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/constants/permission.dart';
import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/batch_writer.dart';
import '../../../../core/utils/result.dart';
import '../../../user_management/domain/entities/audit_action.dart';
import '../../../user_management/domain/entities/audit_log.dart';
import '../../../user_management/domain/entities/user_change_actor.dart';
import '../../../user_management/domain/repositories/audit_log_repository.dart';
import '../../domain/entities/permission_definition.dart';
import '../../domain/entities/role_definition.dart';
import '../../domain/repositories/role_repository.dart';
import '../datasources/role_remote_data_source.dart';
import '../models/permission_model.dart';
import '../models/role_model.dart';

class RoleRepositoryImpl implements RoleRepository {
  const RoleRepositoryImpl(this._remote, this._auditLogs, this._newBatch);

  final RoleRemoteDataSource _remote;
  final AuditLogRepository _auditLogs;

  /// Her işlem için yeni bir [BatchWriter] üretir.
  final BatchWriter Function() _newBatch;

  @override
  Stream<List<RoleDefinition>> watchRoles() => _remote
      .watchRoles()
      .map((docs) => [for (final doc in docs) ?roleFromFirestore(doc.id, doc.data)])
      .transform(_mapErrors());

  @override
  Stream<RoleDefinition?> watchRole(AppRole role) => _remote
      .watchRole(role.code)
      .map((doc) => doc == null ? null : roleFromFirestore(doc.id, doc.data))
      .transform(_mapErrors());

  @override
  Stream<List<PermissionDefinition>> watchPermissions() => _remote
      .watchPermissions()
      .map((docs) => [for (final doc in docs) ?permissionFromFirestore(doc.id, doc.data)])
      .transform(_mapErrors());

  @override
  Future<Result<void>> setPermission(
    RoleDefinition role,
    Permission permission, {
    required bool isGranted,
    required UserChangeActor actor,
  }) async {
    try {
      final batch = _newBatch()
        ..update(FirestoreCollections.roles, role.role.code, {
          // Listenin tamamı değil yalnızca bu yetki değişir; aynı anda çalışan iki admin birbirini ezmez.
          'permissionIds':
              isGranted ? FieldValue.arrayUnion([permission.id]) : FieldValue.arrayRemove([permission.id]),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      _auditLogs.addToBatch(
        batch,
        AuditLog(
          actorId: actor.id,
          actorRole: actor.role,
          action: AuditAction.rolePermissionChanged,
          targetId: role.role.code,
          details: {'roleName': role.name, 'permissionId': permission.id, 'isGranted': isGranted},
        ),
      );
      await batch.commit();
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }

  static StreamTransformer<T, T> _mapErrors<T>() => StreamTransformer.fromHandlers(
        handleError: (error, _, sink) => sink.addError(FirebaseErrorMapper.map(error)),
      );
}
