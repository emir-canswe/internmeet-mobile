import '../../../../core/constants/app_role.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/posting.dart';
import '../repositories/posting_repository.dart';

class RemovePostingParams {
  const RemovePostingParams({required this.posting, required this.actorId, required this.actorRole});

  final Posting posting;
  final String actorId;
  final AppRole actorRole;
}

/// Kariyer merkezi uygunsuz ilanı yayından kaldırır (FR-POST-07).
class RemovePostingByCareerCenterUseCase implements UseCase<void, RemovePostingParams> {
  const RemovePostingByCareerCenterUseCase(this._repository);
  final PostingRepository _repository;

  @override
  Future<Result<void>> call(RemovePostingParams params) async => params.posting.isPublished
      ? _repository.removeByCareerCenter(params.posting, actorId: params.actorId, actorRole: params.actorRole)
      : const Error(ValidationFailure('Bu ilan zaten yayında değil.'));
}
