import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/interview.dart';
import '../entities/interview_result.dart';
import '../repositories/interview_repository.dart';
import '../services/interview_validators.dart';

class RecordInterviewResultParams {
  const RecordInterviewResultParams({required this.interview, required this.result, this.evaluation});

  final Interview interview;
  final InterviewResult result;
  final String? evaluation;
}

/// Mülakat sonucunu kaydeder (FR-INT-04). Başvuruyu kabul ya da reddetmez (INT-R7).
class RecordInterviewResultUseCase implements UseCase<void, RecordInterviewResultParams> {
  const RecordInterviewResultUseCase(this._repository);
  final InterviewRepository _repository;

  @override
  Future<Result<void>> call(RecordInterviewResultParams params) async {
    if (!params.interview.isScheduled) {
      return const Error(ValidationFailure('Bu mülakata sonuç girilemez.'));
    }
    if (!params.interview.hasStarted) {
      return const Error(ValidationFailure('Sonuç ancak mülakat saatinden sonra girilebilir.')); // INT-R6
    }
    final error = InterviewValidators.evaluation(params.evaluation);
    if (error != null) return Error(ValidationFailure(error));
    return _repository.recordResult(params.interview, params.result, evaluation: params.evaluation);
  }
}
