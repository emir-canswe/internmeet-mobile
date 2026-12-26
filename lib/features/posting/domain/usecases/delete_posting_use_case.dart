import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/posting.dart';
import '../repositories/posting_repository.dart';

/// Başvurusu olmayan ilanı siler (FR-POST-03, POST-R9).
class DeletePostingUseCase implements UseCase<void, Posting> {
  const DeletePostingUseCase(this._repository);
  final PostingRepository _repository;

  @override
  Future<Result<void>> call(Posting posting) async => posting.canBeDeleted
      ? _repository.delete(posting)
      : const Error(ValidationFailure('Başvurusu olan ilan silinemez; yalnızca kapatılabilir.'));
}
