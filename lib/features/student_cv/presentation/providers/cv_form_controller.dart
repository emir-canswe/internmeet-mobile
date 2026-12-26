import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/cv_item.dart';
import '../../domain/entities/student_profile.dart';
import '../../domain/usecases/save_cv_item_use_case.dart';
import 'cv_providers.dart';

final cvFormControllerProvider =
    AsyncNotifierProvider.autoDispose<CvFormController, void>(CvFormController.new);

/// CV kaydetme ve silme işlemleri; işlem sürerken loading. Metotlar başarılıysa null döner.
class CvFormController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<Failure?> saveProfile(StudentProfile profile) =>
      _run(() => ref.read(savePersonalInfoUseCaseProvider)(profile));

  Future<Failure?> saveItem(CvItem item) => _run(() => ref.read(saveCvItemUseCaseProvider)(_params(item)));

  Future<Failure?> deleteItem(CvItem item) => _run(() => ref.read(deleteCvItemUseCaseProvider)(_params(item)));

  CvItemParams _params(CvItem item) => CvItemParams(studentId: ref.read(sessionProvider).userId!, item: item);

  Future<Failure?> _run(Future<Result<void>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    if (ref.mounted) state = const AsyncData(null);
    return result.when(success: (_) => null, failure: (failure) => failure);
  }
}
