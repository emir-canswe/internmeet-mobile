import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_role.dart';
import '../../domain/entities/application_status.dart';
import '../../domain/entities/status_history_entry.dart';

/// Firestore dokümanı ↔ [StatusHistoryEntry] dönüşümleri – docs/04 §3.14.
StatusHistoryEntry statusHistoryFromFirestore(Map<String, dynamic> data) => StatusHistoryEntry(
      fromStatus: data['fromStatus'] == null ? null : ApplicationStatus.fromCode(data['fromStatus'] as String),
      toStatus: ApplicationStatus.fromCode(data['toStatus'] as String?),
      changedByRole: data['changedByRole'] == AppRole.company.code ? AppRole.company : AppRole.student,
      note: data['note'] as String?,
      changedAt: (data['changedAt'] as Timestamp?)?.toDate(),
    );

Map<String, Object?> statusHistoryToFirestore({
  required ApplicationStatus? from,
  required ApplicationStatus to,
  required String changedBy,
  required AppRole changedByRole,
  String? note,
}) =>
    {
      'fromStatus': from?.code,
      'toStatus': to.code,
      'changedBy': changedBy,
      'changedByRole': changedByRole.code,
      'note': note,
      'changedAt': FieldValue.serverTimestamp(),
    };
