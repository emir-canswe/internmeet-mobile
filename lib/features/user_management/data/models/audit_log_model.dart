import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_role.dart';
import '../../domain/entities/audit_action.dart';
import '../../domain/entities/audit_log.dart';

/// Yeni işlem kaydının Firestore alanları – docs/04 §3.22. Zamanı sunucu belirler (DB-12).
Map<String, Object?> auditLogToFirestore(AuditLog log) => {
      'actorId': log.actorId,
      'actorRole': log.actorRole.code,
      'action': log.action.code,
      'targetType': log.targetType.code,
      'targetId': log.targetId,
      'details': log.details,
      'createdAt': FieldValue.serverTimestamp(),
    };

/// Tanınmayan işlem türünde null döner; ör. uygulamanın eski sürümü yeni bir kaydı okursa liste bozulmaz.
AuditLog? auditLogFromFirestore(String id, Map<String, dynamic> data) {
  final action = AuditAction.fromCode(data['action'] as String?);
  if (action == null) return null;
  return AuditLog(
    id: id,
    actorId: data['actorId'] as String? ?? '',
    actorRole: AppRole.fromCode(data['actorRole'] as String?),
    action: action,
    targetId: data['targetId'] as String? ?? '',
    details: Map<String, Object?>.from(data['details'] as Map? ?? const {}),
    createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
  );
}
