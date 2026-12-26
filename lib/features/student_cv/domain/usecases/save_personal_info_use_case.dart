import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/student_profile.dart';
import '../repositories/cv_repository.dart';
import '../services/cv_completion_calculator.dart';
import '../services/cv_validators.dart';

/// Kişisel bilgileri kaydeder; profil yoksa oluşturur (FR-CV-01, CV-R1).
class SavePersonalInfoUseCase implements UseCase<void, StudentProfile> {
  const SavePersonalInfoUseCase(this._repository);
  final CvRepository _repository;

  @override
  Future<Result<void>> call(StudentProfile profile) async {
    final error = CvValidators.profile(profile);
    if (error != null) return Error(ValidationFailure(error));

    final current = await _repository.getCv(profile.userId);
    return current.when(
      failure: (failure) async => Error(failure),
      success: (cv) =>
          _repository.saveProfile(profile, CvCompletionCalculator.calculate(cv.withProfile(profile))),
    );
  }
}
