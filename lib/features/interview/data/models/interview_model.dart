import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/utils/validators.dart';
import '../../../application/domain/entities/application.dart';
import '../../domain/entities/interview.dart';
import '../../domain/entities/interview_info.dart';
import '../../domain/entities/interview_result.dart';
import '../../domain/entities/interview_status.dart';
import '../../domain/entities/interview_type.dart';

/// Firestore dokümanı ↔ [Interview] dönüşümleri – docs/04 §3.15.
Interview interviewFromFirestore(String id, Map<String, dynamic> data) {
  String text(String field) => data[field] as String? ?? '';
  return Interview(
    id: id,
    applicationId: text('applicationId'),
    postingTitle: text('postingTitle'),
    companyId: text('companyId'),
    companyName: text('companyName'),
    studentId: text('studentId'),
    studentName: text('studentName'),
    info: InterviewInfo(
      scheduledAt: (data['scheduledAt'] as Timestamp).toDate(),
      durationMinutes: data['durationMinutes'] as int? ?? 0,
      type: InterviewType.fromCode(data['type'] as String?),
      meetingLink: data['meetingLink'] as String?,
      location: data['location'] as String?,
      note: data['note'] as String?,
    ),
    status: InterviewStatus.fromCode(data['status'] as String?),
    result: InterviewResult.fromCode(data['result'] as String?),
    evaluation: data['evaluation'] as String?,
  );
}

/// Formdan gelen alanlar. Türe uymayan alan (ör. yüz yüze mülakatta link) boşaltılır.
Map<String, Object?> interviewInfoToFirestore(InterviewInfo info) => {
      'scheduledAt': Timestamp.fromDate(info.scheduledAt),
      'durationMinutes': info.durationMinutes,
      'type': info.type.code,
      'meetingLink': info.type == InterviewType.online ? Validators.normalizeUrl(info.meetingLink) : null,
      'location': info.type == InterviewType.onsite ? Validators.emptyToNull(info.location) : null,
      'note': Validators.emptyToNull(info.note),
      'updatedAt': FieldValue.serverTimestamp(),
    };

/// Yeni mülakat her zaman `scheduled` başlar.
Map<String, Object?> interviewToFirestore(Application application, InterviewInfo info, String createdBy) => {
      ...interviewInfoToFirestore(info),
      'applicationId': application.id,
      'postingId': application.postingId,
      'postingTitle': application.postingTitle,
      'companyId': application.companyId,
      'companyName': application.companyName,
      'studentId': application.studentId,
      'studentName': application.studentName,
      'status': InterviewStatus.scheduled.code,
      'result': null,
      'evaluation': null,
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
    };
