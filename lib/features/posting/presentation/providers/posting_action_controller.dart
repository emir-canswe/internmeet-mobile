import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/result.dart';
import '../../../company/domain/entities/company.dart';
import '../../domain/entities/posting.dart';
import '../../domain/usecases/change_posting_status_use_case.dart';
import '../../domain/usecases/remove_posting_by_career_center_use_case.dart';
import 'posting_list_controller.dart';
import 'posting_providers.dart';

final postingActionControllerProvider =
    AsyncNotifierProvider.autoDispose<PostingActionController, void>(PostingActionController.new);

/// İlanı yayına alma, kapatma, silme ve kaldırma; işlem sürerken loading. Başarılıysa null döner.
class PostingActionController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Failure?> publish(Posting posting, Company company) => _changeStatus(posting, company, publish: true);
  Future<Failure?> close(Posting posting, Company company) => _changeStatus(posting, company, publish: false);

  Future<Failure?> delete(Posting posting) =>
      _run(posting, () => ref.read(deletePostingUseCaseProvider)(posting));

  Future<Failure?> removeByCareerCenter(Posting posting) {
    final session = ref.read(sessionProvider);
    return _run(
      posting,
      () => ref.read(removePostingByCareerCenterUseCaseProvider)(
          RemovePostingParams(posting: posting, actorId: session.userId!, actorRole: session.role)),
    );
  }

  Future<Failure?> _changeStatus(Posting posting, Company company, {required bool publish}) => _run(
        posting,
        () => ref.read(changePostingStatusUseCaseProvider)(
            ChangePostingStatusParams(posting: posting, company: company, publish: publish)),
      );

  Future<Failure?> _run(Posting posting, Future<Result<void>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    if (ref.mounted) {
      state = const AsyncData(null);
      // Açık olan liste ve detay sayfası yeni durumu göstersin.
      ref
        ..invalidate(postingByIdProvider(posting.id))
        ..invalidate(postingListControllerProvider);
    }
    return result.when(success: (_) => null, failure: (failure) => failure);
  }
}
