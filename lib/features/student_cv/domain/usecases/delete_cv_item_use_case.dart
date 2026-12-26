import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../repositories/cv_repository.dart';
import '../services/cv_completion_calculator.dart';
import 'save_cv_item_use_case.dart';

/// CV kaydını siler; doluluk oranı ve başvuru uygunluğu yeniden hesaplanır (CV-R4).
class DeleteCvItemUseCase implements UseCase<void, CvItemParams> {
  const DeleteCvItemUseCase(this._repository);
  final CvRepository _repository;

  @override
  Future<Result<void>> call(CvItemParams params) async {
    final CvItemParams(:studentId, :item) = params;
    final current = await _repository.getCv(studentId);
    return current.when(
      failure: (failure) async => Error(failure),
      success: (cv) =>
          _repository.deleteItem(studentId, item, CvCompletionCalculator.calculate(cv.withoutItem(item))),
    );
  }
}
