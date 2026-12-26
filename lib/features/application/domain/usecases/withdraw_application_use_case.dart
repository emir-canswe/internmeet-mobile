import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/application.dart';
import '../repositories/application_repository.dart';
import '../services/application_status_policy.dart';

/// Öğrenci sonuçlanmamış başvurusunu geri çeker (FR-APP-04).
class WithdrawApplicationUseCase implements UseCase<void, Application> {
  const WithdrawApplicationUseCase(this._repository);
  final ApplicationRepository _repository;

  @override
  Future<Result<void>> call(Application application) async =>
      ApplicationStatusPolicy.canStudentWithdraw(application.status)
          ? _repository.withdraw(application)
          : const Error(ValidationFailure('Sonuçlanmış başvuru geri çekilemez.'));
}
