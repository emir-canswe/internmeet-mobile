import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/interview.dart';
import '../entities/interview_info.dart';
import '../repositories/interview_repository.dart';
import '../services/interview_validators.dart';

class UpdateInterviewParams {
  const UpdateInterviewParams({required this.interview, required this.info, required this.changedBy});

  final Interview interview;
  final InterviewInfo info;
  final String changedBy;
}

/// Planlanmış mülakatın bilgilerini değiştirir (FR-INT-02).
class UpdateInterviewUseCase implements UseCase<void, UpdateInterviewParams> {
  const UpdateInterviewUseCase(this._repository);
  final InterviewRepository _repository;

  @override
  Future<Result<void>> call(UpdateInterviewParams params) async {
    if (!params.interview.isScheduled) {
      return const Error(ValidationFailure('Yalnızca planlanmış mülakat değiştirilebilir.'));
    }
    final error = InterviewValidators.all(params.info);
    if (error != null) return Error(ValidationFailure(error));
    return _repository.update(params.interview, params.info, changedBy: params.changedBy);
  }
}
