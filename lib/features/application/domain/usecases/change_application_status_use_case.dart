import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/application.dart';
import '../entities/application_status.dart';
import '../repositories/application_repository.dart';
import '../services/application_status_policy.dart';
import '../services/application_validators.dart';

class ChangeApplicationStatusParams {
  const ChangeApplicationStatusParams({
    required this.application,
    required this.to,
    required this.changedBy,
    this.note,
  });

  final Application application;
  final ApplicationStatus to;
  final String changedBy;

  /// Redde zorunlu.
  final String? note;
}

/// Şirket başvurunun durumunu değiştirir (FR-APP-06).
class ChangeApplicationStatusUseCase implements UseCase<void, ChangeApplicationStatusParams> {
  const ChangeApplicationStatusUseCase(this._repository);
  final ApplicationRepository _repository;

  @override
  Future<Result<void>> call(ChangeApplicationStatusParams params) async {
    final from = params.application.status;
    if (!ApplicationStatusPolicy.canCompanyChange(from, params.to)) {
      return Error(ValidationFailure(
          'Başvuru "${from.displayName}" durumundan "${params.to.displayName}" durumuna geçirilemez.'));
    }
    if (params.to == ApplicationStatus.rejected) {
      final error = ApplicationValidators.rejectionNote(params.note);
      if (error != null) return Error(ValidationFailure(error));
    }
    return _repository.changeStatus(
      params.application,
      params.to,
      changedBy: params.changedBy,
      note: params.note?.trim(),
    );
  }
}
