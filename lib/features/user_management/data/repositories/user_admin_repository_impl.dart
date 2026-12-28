import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/batch_writer.dart';
import '../../../../core/utils/list_page.dart';
import '../../../../core/utils/result.dart';
import '../../../auth/data/models/app_user_model.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../domain/entities/audit_action.dart';
import '../../domain/entities/audit_log.dart';
import '../../domain/entities/user_change_actor.dart';
import '../../domain/entities/user_filter.dart';
import '../../domain/repositories/audit_log_repository.dart';
import '../../domain/repositories/user_admin_repository.dart';
import '../datasources/user_admin_remote_data_source.dart';

class UserAdminRepositoryImpl implements UserAdminRepository {
  const UserAdminRepositoryImpl(this._remote, this._auditLogs, this._newBatch);

  final UserAdminRemoteDataSource _remote;
  final AuditLogRepository _auditLogs;

  /// Her işlem için yeni bir [BatchWriter] üretir.
  final BatchWriter Function() _newBatch;

  static const pageSize = 20;

  @override
  Future<Result<ListPage<AppUser>>> search(UserFilter filter, {Object? cursor}) => _guard(() async {
        final page = await _remote.fetchPage(
          emailPrefix: filter.emailPrefix.isEmpty ? null : filter.emailPrefix,
          role: filter.role?.code,
          cursor: cursor,
          limit: pageSize,
        );
        return ListPage<AppUser>(
          [for (final doc in page.documents) AppUserModel.fromFirestore(doc.id, doc.data)],
          nextCursor: page.cursor,
        );
      });

  @override
  Future<Result<AppUser>> getById(String userId) => _guard(() async {
        final doc = await _remote.fetchById(userId);
        return AppUserModel.fromFirestore(doc.id, doc.data);
      });

  @override
  Future<Result<int>> countActiveAdmins() => _guard(_remote.countActiveAdmins);

  @override
  Future<Result<void>> changeRole(AppUser user, AppRole newRole, UserChangeActor actor) => _write(
        user,
        actor,
        change: {'role': newRole.code},
        action: AuditAction.userRoleChanged,
        details: {'oldRole': user.role.code, 'newRole': newRole.code},
      );

  @override
  Future<Result<void>> setActive(AppUser user, {required bool isActive, required UserChangeActor actor}) => _write(
        user,
        actor,
        change: {'isActive': isActive},
        action: isActive ? AuditAction.userActivated : AuditAction.userDeactivated,
      );

  /// Değişiklik ve işlem kaydı tek batch'te gider: ya ikisi de yazılır ya hiçbiri (USR-R1, USR-R2).
  Future<Result<void>> _write(
    AppUser user,
    UserChangeActor actor, {
    required Map<String, Object?> change,
    required AuditAction action,
    Map<String, Object?> details = const {},
  }) =>
      _guard(() async {
        final batch = _newBatch()
          ..update(FirestoreCollections.users, user.uid, {...change, 'updatedAt': FieldValue.serverTimestamp()});
        _auditLogs.addToBatch(
          batch,
          AuditLog(
            actorId: actor.id,
            actorRole: actor.role,
            action: action,
            targetId: user.uid,
            details: {'userName': user.fullName, ...details},
          ),
        );
        await batch.commit();
      });

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }
}
