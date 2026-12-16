import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_role.dart';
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

  @override
  List<Object?> get props => [id, actorId, actorRole, action, targetId, details, createdAt];
}
