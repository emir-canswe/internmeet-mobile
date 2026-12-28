import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/permission.dart';
import 'audit_action.dart';

/// `audit_logs` koleksiyonundaki bir kayıt – docs/04 §3.22.
/// Yalnızca oluşturulur; güncellenmez ve silinmez (Security Rules da bunu zorlar, AT-19).
class AuditLog extends Equatable {
  const AuditLog({
    this.id,
    required this.actorId,
    required this.actorRole,
    required this.action,
    required this.targetId,
    this.details = const {},
    this.createdAt,
  });

  final String? id;

  /// İşlemi yapan kullanıcı ve o anki rolü.
  final String actorId;
  final AppRole actorRole;
  final AuditAction action;
  final String targetId;

  /// Ek bilgi, ör. `{ "oldRole": "student", "newRole": "career_center" }`.
  final Map<String, Object?> details;

  /// Yeni kayıtta null; zamanı sunucu verir.
  final DateTime? createdAt;

  /// Hedef türü işlemden türetilir (ör. `company.approved` → `company`).
  AuditTargetType get targetType => action.targetType;

  /// İşlemin yapıldığı kullanıcı, şirket ya da ilanın adı; kayıtta yoksa ID'si.
  String get targetName {
    final name = switch (targetType) {
      AuditTargetType.user => details['userName'],
      AuditTargetType.company => details['companyName'],
      AuditTargetType.posting => details['postingTitle'],
      AuditTargetType.role => details['roleName'],
    };
    return name is String && name.isNotEmpty ? name : targetId;
  }

  /// Ek açıklama (ör. "Öğrenci → Kariyer Merkezi"); yoksa null.
  String? get description => switch (action) {
        AuditAction.userRoleChanged =>
          '${_roleName(details['oldRole'])} → ${_roleName(details['newRole'])}',
        AuditAction.rolePermissionChanged => _permissionChange,
        AuditAction.companyRejected => details['reason'] as String?,
        AuditAction.postingRemoved => details['companyName'] as String?,
        _ => null,
      };

  /// Ör. "Kayıtlı ilan: Ekle yetkisi kaldırıldı".
  String get _permissionChange {
    final permission = Permission.fromId('${details['permissionId']}');
    final name = permission == null
        ? details['permissionId']
        : '${permission.moduleName}: ${permission.actionName}';
    return '$name yetkisi ${details['isGranted'] == true ? 'verildi' : 'kaldırıldı'}';
  }

  static String _roleName(Object? code) => AppRole.fromCode(code as String?).displayName;

  @override
  List<Object?> get props => [id, actorId, actorRole, action, targetId, details, createdAt];
}
