import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/student_cv.dart';
import '../repositories/cv_repository.dart';

/// Şirketin, kendisine başvuran öğrencinin CV'sini okuması (FR-CV-09).
/// Başvurmamış öğrencide güvenlik kuralı reddeder → `PermissionFailure`.
class GetStudentCvUseCase implements UseCase<StudentCv, String> {
  const GetStudentCvUseCase(this._repository);
  final CvRepository _repository;

  @override
  Future<Result<StudentCv>> call(String studentId) => _repository.getCv(studentId);
}
