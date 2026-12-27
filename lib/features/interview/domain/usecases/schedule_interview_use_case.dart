import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../application/domain/entities/application.dart';
import '../../../application/domain/entities/application_status.dart';
import '../entities/interview.dart';
import '../entities/interview_info.dart';
import '../repositories/interview_repository.dart';
import '../services/interview_validators.dart';

class ScheduleInterviewParams {
  const ScheduleInterviewParams({required this.application, required this.info, required this.createdBy});

  final Application application;
  final InterviewInfo info;
  final String createdBy;
}

/// Mülakat planlama (FR-INT-01).
class ScheduleInterviewUseCase implements UseCase<void, ScheduleInterviewParams> {
  const ScheduleInterviewUseCase(this._repository);
  final InterviewRepository _repository;

  @override
  Future<Result<void>> call(ScheduleInterviewParams params) async {
    final application = params.application;
    if (application.status != ApplicationStatus.interview) {
      return const Error(
          ValidationFailure('Mülakat yalnızca mülakat aşamasındaki başvuruya planlanabilir.')); // INT-R1
    }
    final error = InterviewValidators.all(params.info);
    if (error != null) return Error(ValidationFailure(error));

    final existing = await _repository
        .getOfApplication((applicationId: application.id, companyId: application.companyId, studentId: null));
    switch (existing) {
      case Error(:final failure):
        return Error(failure);
      case Success(data: final interviews):
        if (interviews.any((interview) => interview.isScheduled)) {
          return const Error(ValidationFailure('Bu başvurunun zaten planlanmış bir mülakatı var.')); // INT-R5
        }
        return _repository.schedule(
          application,
          params.info,
          interviewId: Interview.idOf(application.id, interviews.length + 1),
          createdBy: params.createdBy,
        );
    }
  }
}
