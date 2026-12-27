import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/session/session.dart';
import '../../../../core/utils/result.dart';
import '../../../application/domain/entities/application.dart';
import '../../domain/entities/interview.dart';
import '../../domain/entities/interview_info.dart';
import '../../domain/entities/interview_result.dart';
import '../../domain/usecases/cancel_interview_use_case.dart';
import '../../domain/usecases/record_interview_result_use_case.dart';
import '../../domain/usecases/schedule_interview_use_case.dart';
import '../../domain/usecases/update_interview_use_case.dart';
import 'interview_providers.dart';

final interviewActionControllerProvider =
    AsyncNotifierProvider.autoDispose<InterviewActionController, void>(InterviewActionController.new);

/// Planlama, güncelleme, iptal ve sonuç girme; işlem sürerken loading. Metotlar başarılıysa null döner.
class InterviewActionController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  String get _userId => ref.read(sessionProvider).userId!;

  Future<Failure?> schedule(Application application, InterviewInfo info) =>
      _run(() => ref.read(scheduleInterviewUseCaseProvider)(
          ScheduleInterviewParams(application: application, info: info, createdBy: _userId)));

  Future<Failure?> edit(Interview interview, InterviewInfo info) =>
      _run(() => ref.read(updateInterviewUseCaseProvider)(
          UpdateInterviewParams(interview: interview, info: info, changedBy: _userId)));

  Future<Failure?> cancel(Interview interview) => _run(() => ref.read(cancelInterviewUseCaseProvider)(
      CancelInterviewParams(interview: interview, changedBy: _userId)));

  Future<Failure?> recordResult(Interview interview, InterviewResult result, {String? evaluation}) =>
      _run(() => ref.read(recordInterviewResultUseCaseProvider)(
          RecordInterviewResultParams(interview: interview, result: result, evaluation: evaluation)));

  Future<Failure?> _run(Future<Result<void>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    if (ref.mounted) state = const AsyncData(null);
    return result.when(success: (_) => null, failure: (failure) => failure);
  }
}
