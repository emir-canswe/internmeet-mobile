import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/result.dart';
import '../../../company/domain/entities/company.dart';
import '../../domain/entities/posting.dart';
import '../../domain/entities/posting_info.dart';
import '../../domain/usecases/create_posting_use_case.dart';
import '../../domain/usecases/update_posting_use_case.dart';
import 'posting_providers.dart';

final postingFormControllerProvider =
    AsyncNotifierProvider.autoDispose<PostingFormController, void>(PostingFormController.new);

/// İlan formunu kaydeder; işlem sürerken loading. Başarılıysa null döner.
class PostingFormController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// [posting] null ise yeni ilan oluşturur.
  Future<Failure?> save(PostingInfo info, {required Company company, Posting? posting, required bool publish}) async {
    state = const AsyncLoading();
    final Result<void> result = posting == null
        ? await ref.read(createPostingUseCaseProvider)(CreatePostingParams(
            company: company,
            createdBy: ref.read(sessionProvider).userId!,
            info: info,
            publish: publish,
          ))
        : await ref.read(updatePostingUseCaseProvider)(
            UpdatePostingParams(posting: posting, company: company, info: info, publish: publish));
    if (ref.mounted) {
      state = const AsyncData(null);
      if (posting != null) ref.invalidate(postingByIdProvider(posting.id));
    }
    return result.when(success: (_) => null, failure: (failure) => failure);
  }
}
