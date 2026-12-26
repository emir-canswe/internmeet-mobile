import '../../../../core/utils/result.dart';
import '../entities/cv_item.dart';
import '../entities/student_cv.dart';
import '../entities/student_profile.dart';
import '../services/cv_completion_calculator.dart';

/// Öğrenci CV'sinin okunması ve yazılması. Her yazma, yeni doluluk bilgisini de aynı işlemde kaydeder (CV-R4).
abstract interface class CvRepository {
  Stream<StudentCv> watchCv(String studentId);

  Future<Result<StudentCv>> getCv(String studentId);

  /// Ad soyad değiştiyse `users.fullName` de güncellenir (CV-R7).
  Future<Result<void>> saveProfile(StudentProfile profile, CvCompletion completion);

  Future<Result<void>> saveItem(String studentId, CvItem item, CvCompletion completion);

  Future<Result<void>> deleteItem(String studentId, CvItem item, CvCompletion completion);
}
