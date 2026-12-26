import '../entities/student_cv.dart';
import '../repositories/cv_repository.dart';

/// Öğrencinin kendi CV'sini canlı izler; değişiklik ekrana kendiliğinden yansır.
class WatchMyCvUseCase {
  const WatchMyCvUseCase(this._repository);
  final CvRepository _repository;

  Stream<StudentCv> call(String studentId) => _repository.watchCv(studentId);
}
