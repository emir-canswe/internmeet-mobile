import 'package:cloud_firestore/cloud_firestore.dart';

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
