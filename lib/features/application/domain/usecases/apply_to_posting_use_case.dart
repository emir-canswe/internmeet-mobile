import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/application_draft.dart';
import '../repositories/application_repository.dart';
import '../services/application_validators.dart';

/// İlana başvuru (FR-APP-01, FR-APP-02). Aynı kontroller güvenlik kurallarında da vardır;
/// buradakiler öğrenciye anlaşılır mesaj göstermek içindir.
class ApplyToPostingUseCase implements UseCase<void, ApplicationDraft> {
  const ApplyToPostingUseCase(this._repository);
  final ApplicationRepository _repository;

  @override
  Future<Result<void>> call(ApplicationDraft draft) async {
    if (!draft.profile.isCvComplete) {
      return const Error(ValidationFailure('Başvurmak için CV\'nizi tamamlayın.')); // FR-CV-08
    }
    if (!draft.posting.isOpenForApplication) {
      return const Error(ValidationFailure('Bu ilan başvuruya kapalı.'));
    }
    final error = ApplicationValidators.coverLetter(draft.coverLetter);
    if (error != null) return Error(ValidationFailure(error));

    final hasApplied =
        await _repository.hasApplied(studentId: draft.profile.userId, postingId: draft.posting.id);
    return switch (hasApplied) {
      Success(data: true) => const Error(ValidationFailure('Bu ilana zaten başvurdunuz.')),
      Success() => await _repository.apply(draft),
      Error(:final failure) => Error(failure),
    };
  }
}
