import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/utils/validators.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/application_draft.dart';
import '../../domain/entities/application_status.dart';

/// Firestore dokümanı ↔ [Application] dönüşümleri – docs/04 §3.13.
Application applicationFromFirestore(String id, Map<String, dynamic> data) {
  String text(String field) => data[field] as String? ?? '';
  return Application(
    id: id,
    postingId: text('postingId'),
    postingTitle: text('postingTitle'),
    companyId: text('companyId'),
    companyName: text('companyName'),
    studentId: text('studentId'),
    studentName: text('studentName'),
    studentUniversity: text('studentUniversity'),
    status: ApplicationStatus.fromCode(data['status'] as String?),
    coverLetter: data['coverLetter'] as String?,
    createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
  );
}

/// Yeni başvuru her zaman `pending` başlar.
Map<String, Object?> applicationToFirestore(ApplicationDraft draft) => {
      'postingId': draft.posting.id,
      'postingTitle': draft.posting.info.title,
      'companyId': draft.posting.companyId,
      'companyName': draft.posting.companyName,
      'studentId': draft.profile.userId,
      'studentName': draft.profile.fullName,
      'studentUniversity': draft.universityName,
      'coverLetter': Validators.emptyToNull(draft.coverLetter),
      'status': ApplicationStatus.pending.code,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
