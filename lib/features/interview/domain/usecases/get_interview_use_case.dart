import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/interview.dart';
import '../repositories/interview_repository.dart';

/// Düzenlenecek mülakat (S20).
class GetInterviewUseCase implements UseCase<Interview, String> {
  const GetInterviewUseCase(this._repository);
  final InterviewRepository _repository;

  @override
  Future<Result<Interview>> call(String interviewId) async {
    final result = await _repository.getById(interviewId);
    return switch (result) {
      // Güvenlik kuralı olmayan kayıtta da "yetkiniz yok" der.
      Error(failure: PermissionFailure() || NotFoundFailure()) =>
        const Error(NotFoundFailure('Mülakat bulunamadı.')),
      _ => result,
    };
  }
}
