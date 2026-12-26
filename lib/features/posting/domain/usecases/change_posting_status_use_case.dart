import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/use_case.dart';
import '../../../company/domain/entities/company.dart';
import '../entities/posting.dart';
import '../entities/posting_info.dart';
import '../repositories/posting_repository.dart';

class ChangePostingStatusParams {
  const ChangePostingStatusParams({required this.posting, required this.company, required this.publish});

  final Posting posting;
  final Company company;

  /// true: yayına al, false: kapat.
  final bool publish;
}

/// Şirket kendi ilanını yayına alır ya da kapatır (FR-POST-03, FR-POST-04).
class ChangePostingStatusUseCase implements UseCase<void, ChangePostingStatusParams> {
  const ChangePostingStatusUseCase(this._repository);
  final PostingRepository _repository;

  @override
  Future<Result<void>> call(ChangePostingStatusParams params) async {
    final posting = params.posting;
    if (!params.publish) {
      return posting.isPublished
          ? _repository.close(posting)
          : const Error(ValidationFailure('Yalnızca yayındaki ilan kapatılabilir.'));
    }
    final failure = publishFailure(posting, params.company, posting.info);
    return failure == null ? _repository.publish(posting) : Error(failure);
  }

  /// İlan bu bilgilerle yayına alınamıyorsa nedeni. Düzenleme formundaki "Yayınla" da bunu kullanır.
  static Failure? publishFailure(Posting posting, Company company, PostingInfo info) {
    if (!company.isApproved) {
      return const PermissionFailure('İlan yayınlamak için şirketinizin onaylanması gerekiyor.'); // POST-R2
    }
    if (posting.isRemovedByCareerCenter) {
      return const PermissionFailure('Kariyer merkezinin kaldırdığı ilan yeniden yayınlanamaz.');
    }
    if (posting.isPublished) return const ValidationFailure('İlan zaten yayında.');
    if (!info.deadline.isAfter(DateTime.now())) {
      return const ValidationFailure('Son başvuru tarihi geçmiş. Önce ilanı düzenleyip tarihi değiştirin.');
    }
    if (posting.acceptedCount >= info.quota) {
      return const ValidationFailure('Kontenjan dolu. Önce ilanı düzenleyip kontenjanı artırın.');
    }
    return null;
  }
}
