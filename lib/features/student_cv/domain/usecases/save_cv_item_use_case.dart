import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/cv_item.dart';
import '../entities/student_cv.dart';
import '../repositories/cv_repository.dart';
import '../services/cv_completion_calculator.dart';
import '../services/cv_validators.dart';

class CvItemParams {
  const CvItemParams({required this.studentId, required this.item});
  final String studentId;
  final CvItem item;
}

/// Eğitim, deneyim, yetenek, sertifika ya da dil kaydını ekler veya günceller (FR-CV-02..06).
/// Bölüme göre değişen tek şey kaydın sınıfıdır; bu yüzden tek use case yeter.
class SaveCvItemUseCase implements UseCase<void, CvItemParams> {
  const SaveCvItemUseCase(this._repository);
  final CvRepository _repository;

  @override
  Future<Result<void>> call(CvItemParams params) async {
    final CvItemParams(:studentId, :item) = params;
    final error = CvValidators.item(item);
    if (error != null) return Error(ValidationFailure(error));

    final current = await _repository.getCv(studentId);
    return current.when(
      failure: (failure) async => Error(failure),
      success: (cv) async {
        final problem = _check(cv, item);
        if (problem != null) return Error(ValidationFailure(problem));
        return _repository.saveItem(studentId, item, CvCompletionCalculator.calculate(cv.withItem(item)));
      },
    );
  }

  String? _check(StudentCv cv, CvItem item) {
    // CV-R1: diğer bölümler profil dokümanının altında durur.
    if (cv.profile == null) return 'Önce kişisel bilgilerinizi kaydedin.';
    // CV-R5
    if (item is StudentSkill && item.isNew && cv.items.any((o) => o is StudentSkill && o.skillId == item.skillId)) {
      return 'Bu yetenek zaten ekli.';
    }
    return null;
  }
}
