import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../company/domain/entities/company.dart';
import '../entities/posting_info.dart';
import '../repositories/posting_repository.dart';
import '../services/posting_validators.dart';

class CreatePostingParams {
  const CreatePostingParams({
    required this.company,
    required this.createdBy,
    required this.info,
    required this.publish,
  });

  final Company company;
  final String createdBy;
  final PostingInfo info;

  /// false: taslak olarak kaydet.
  final bool publish;
}

/// Yeni ilan (FR-POST-01). Onaysız şirket yalnızca taslak kaydedebilir (POST-R2).
class CreatePostingUseCase implements UseCase<void, CreatePostingParams> {
  const CreatePostingUseCase(this._repository);
  final PostingRepository _repository;

  @override
  Future<Result<void>> call(CreatePostingParams params) async {
    if (params.publish && !params.company.isApproved) {
      return const Error(PermissionFailure('İlan yayınlamak için şirketinizin onaylanması gerekiyor.'));
    }
    final error = PostingValidators.info(params.info);
    if (error != null) return Error(ValidationFailure(error));
    return _repository.create(
      params.info,
      company: params.company,
      createdBy: params.createdBy,
      publish: params.publish,
    );
  }
}
