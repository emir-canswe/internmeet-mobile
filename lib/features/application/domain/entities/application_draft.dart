import '../../../posting/domain/entities/posting.dart';
import '../../../student_cv/domain/entities/student_profile.dart';

/// Henüz gönderilmemiş başvuru.
class ApplicationDraft {
  const ApplicationDraft({
    required this.posting,
    required this.profile,
    required this.universityName,
    this.coverLetter,
  });

  final Posting posting;
  final StudentProfile profile;
  final String universityName;
  final String? coverLetter;
}
