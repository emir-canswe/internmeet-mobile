import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/interview.dart';
import '../repositories/interview_repository.dart';

class CancelInterviewParams {
  const CancelInterviewParams({required this.interview, required this.changedBy});

  final Interview interview;
  final String changedBy;
}

/// Planlanmış mülakatı iptal eder (FR-INT-02, INT-R8).
class CancelInterviewUseCase implements UseCase<void, CancelInterviewParams> {
  const CancelInterviewUseCase(this._repository);
  final InterviewRepository _repository;

  @override
  Future<Result<void>> call(CancelInterviewParams params) async => params.interview.isScheduled
      ? _repository.cancel(params.interview, changedBy: params.changedBy)
      : const Error(ValidationFailure('Yalnızca planlanmış mülakat iptal edilebilir.'));
}
