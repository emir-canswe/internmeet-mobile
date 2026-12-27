import 'dart:async';

import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_info.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_result.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_status.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_type.dart';
import 'package:internmeet_mobile/features/interview/domain/repositories/interview_repository.dart';

/// Bellekte çalışan sahte repository; yazılanlar canlı listelere yansır.
class FakeInterviewRepository implements InterviewRepository {
  FakeInterviewRepository([List<Interview> interviews = const []]) : interviews = [...interviews];

  final List<Interview> interviews;
  Failure? nextFailure;
  final _changes = StreamController<void>.broadcast();

  Stream<List<Interview>> _watch(bool Function(Interview) test) async* {
    yield interviews.where(test).toList();
    yield* _changes.stream.map((_) => interviews.where(test).toList());
  }

  Future<Result<void>> _write(void Function() action) async {
    if (nextFailure != null) return Error(nextFailure!);
    action();
    _changes.add(null);
    return const Success(null);
  }

  void _replace(Interview interview) =>
      interviews[interviews.indexWhere((item) => item.id == interview.id)] = interview;

  @override
  Stream<List<Interview>> watchOfStudent(String studentId) => _watch((_) => true);

  @override
  Stream<List<Interview>> watchOfApplication(InterviewFilter filter) =>
      _watch((item) => item.applicationId == filter.applicationId);

  @override
  Future<Result<List<Interview>>> getOfApplication(InterviewFilter filter) async =>
      Success(interviews.where((item) => item.applicationId == filter.applicationId).toList());

  @override
  Future<Result<Interview>> getById(String interviewId) async =>
      Success(interviews.firstWhere((item) => item.id == interviewId));

  @override
  Future<Result<void>> schedule(Application application, InterviewInfo info,
          {required String interviewId, required String createdBy}) =>
      _write(() => interviews.add(sampleInterview(id: interviewId, applicationId: application.id, info: info)));

  @override
  Future<Result<void>> update(Interview interview, InterviewInfo info, {required String changedBy}) =>
      _write(() => _replace(sampleInterview(id: interview.id, info: info)));

  @override
  Future<Result<void>> cancel(Interview interview, {required String changedBy}) => _write(() => _replace(
      sampleInterview(id: interview.id, info: interview.info, status: InterviewStatus.cancelled)));

  @override
  Future<Result<void>> recordResult(Interview interview, InterviewResult result, {String? evaluation}) =>
      _write(() => _replace(sampleInterview(
          id: interview.id,
          info: interview.info,
          status: InterviewStatus.completed,
          result: result,
          evaluation: evaluation)));
}

/// Varsayılan olarak üç gün sonra, saat 14:30'da.
InterviewInfo sampleInterviewInfo({
  DateTime? scheduledAt,
  int durationMinutes = 30,
  InterviewType type = InterviewType.online,
  String? meetingLink = 'https://meet.google.com/abc',
  String? location,
  String? note,
}) {
  final day = DateTime.now().add(const Duration(days: 3));
  return InterviewInfo(
    scheduledAt: scheduledAt ?? DateTime(day.year, day.month, day.day, 14, 30),
    durationMinutes: durationMinutes,
    type: type,
    meetingLink: meetingLink,
    location: location,
    note: note,
  );
}

/// Saati geçmiş mülakatın bilgileri.
InterviewInfo pastInterviewInfo() =>
    sampleInterviewInfo(scheduledAt: DateTime.now().subtract(const Duration(days: 1)));

Interview sampleInterview({
  String id = 'p1_u1_1',
  String applicationId = 'p1_u1',
  InterviewInfo? info,
  InterviewStatus status = InterviewStatus.scheduled,
  InterviewResult? result,
  String? evaluation,
}) =>
    Interview(
      id: id,
      applicationId: applicationId,
      postingTitle: 'Mobil Uygulama Stajyeri',
      companyId: 'c1',
      companyName: 'Test Yazılım A.Ş.',
      studentId: 'u1',
      studentName: 'Ali Veli',
      info: info ?? sampleInterviewInfo(),
      status: status,
      result: result,
      evaluation: evaluation,
    );
