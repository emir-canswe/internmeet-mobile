import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/result.dart';
import '../../../posting/domain/entities/posting.dart';
import '../../../posting/presentation/providers/posting_providers.dart';
import '../../../student_cv/domain/entities/student_profile.dart';
import '../../../system_data/presentation/providers/lookup_providers.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/application_draft.dart';
import '../../domain/entities/application_status.dart';
import '../../domain/usecases/change_application_status_use_case.dart';
import 'application_providers.dart';

final applicationActionControllerProvider =
    AsyncNotifierProvider.autoDispose<ApplicationActionController, void>(ApplicationActionController.new);

/// Başvurma, geri çekme ve durum değiştirme; işlem sürerken loading. Metotlar başarılıysa null döner.
class ApplicationActionController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Failure?> apply(Posting posting, StudentProfile profile, {String? coverLetter}) =>
      _run(posting.id, () async {
        final String universityName;
        try {
          final universities = await ref.read(universitiesProvider.future);
          universityName =
              universities.where((item) => item.id == profile.universityId).firstOrNull?.name ?? '';
        } on Failure catch (failure) {
          return Error(failure);
        }
        return ref.read(applyToPostingUseCaseProvider)(ApplicationDraft(
          posting: posting,
          profile: profile,
          universityName: universityName,
          coverLetter: coverLetter,
        ));
      });

  Future<Failure?> withdraw(Application application) =>
      _run(application.postingId, () => ref.read(withdrawApplicationUseCaseProvider)(application));

  Future<Failure?> changeStatus(Application application, ApplicationStatus to, {String? note}) => _run(
        application.postingId,
        () => ref.read(changeApplicationStatusUseCaseProvider)(ChangeApplicationStatusParams(
          application: application,
          to: to,
          changedBy: ref.read(sessionProvider).userId!,
          note: note,
        )),
      );

  Future<Failure?> _run(String postingId, Future<Result<void>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    if (ref.mounted) {
      state = const AsyncData(null);
      ref.invalidate(postingByIdProvider(postingId)); // kontenjan ve başvuru sayısı değişmiş olabilir
    }
    return result.when(success: (_) => null, failure: (failure) => failure);
  }
}
