import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../company/domain/entities/company.dart';
import '../entities/posting.dart';
import '../entities/posting_info.dart';
import '../repositories/posting_repository.dart';
import '../services/posting_validators.dart';
import 'change_posting_status_use_case.dart';

class UpdatePostingParams {
  const UpdatePostingParams({
    required this.posting,
    required this.company,
    required this.info,
    this.publish = false,
  });

  /// İlanın kayıtlı hali.
  final Posting posting;
  final Company company;
  final PostingInfo info;

  /// true: kaydederken yayına da al.
  final bool publish;
}

/// İlanı günceller (FR-POST-02).
class UpdatePostingUseCase implements UseCase<void, UpdatePostingParams> {
  const UpdatePostingUseCase(this._repository);
  final PostingRepository _repository;

  @override
  Future<Result<void>> call(UpdatePostingParams params) async {
    final posting = params.posting;
    if (params.publish) {
      final failure = ChangePostingStatusUseCase.publishFailure(posting, params.company, params.info);
      if (failure != null) return Error(failure);
    }
    final error = PostingValidators.info(
      params.info,
      acceptedCount: posting.acceptedCount, // POST-R8
      currentDeadline: posting.isPublished ? posting.info.deadline : null,
    );
    if (error != null) return Error(ValidationFailure(error));
    return _repository.update(posting, params.info, publish: params.publish);
  }
}
