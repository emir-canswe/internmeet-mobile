import 'dart:async';

import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_detail.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_draft.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_status.dart';
import 'package:internmeet_mobile/features/application/domain/entities/status_history_entry.dart';
import 'package:internmeet_mobile/features/application/domain/repositories/application_repository.dart';

/// Bellekte çalışan sahte repository; yazılanlar canlı listelere yansır.
class FakeApplicationRepository implements ApplicationRepository {
  FakeApplicationRepository([List<Application> applications = const []]) : applications = [...applications];

  final List<Application> applications;
  final history = <String, List<StatusHistoryEntry>>{};
  Failure? nextFailure;
  final _changes = StreamController<void>.broadcast();

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  Future<Result<void>> _write(void Function() action) async {
    if (nextFailure != null) return Error(nextFailure!);
    action();
    _changes.add(null);
    return const Success(null);
  }

  void _setStatus(Application old, ApplicationStatus to, AppRole role, String? note) {
    applications[applications.indexWhere((item) => item.id == old.id)] =
        sampleApplication(to, id: old.id, postingId: old.postingId, studentName: old.studentName);
    (history[old.id] ??= []).add(StatusHistoryEntry(
        fromStatus: old.status, toStatus: to, changedByRole: role, note: note, changedAt: DateTime(2026, 12, 25)));
  }

  @override
  Stream<List<Application>> watchOfStudent(String studentId) => _watch(() => [...applications]);

  @override
  Stream<List<Application>> watchOfCompany(String companyId, {String? postingId, required int limit}) =>
      _watch(() => applications
          .where((item) => postingId == null || item.postingId == postingId)
          .take(limit)
          .toList());

  @override
  Stream<List<Application>> watchAll({required int limit}) => _watch(() => applications.take(limit).toList());

  @override
  Stream<ApplicationDetail> watchDetail(String applicationId) => _watch(() => ApplicationDetail(
        application: applications.firstWhere((item) => item.id == applicationId),
        history: [
          StatusHistoryEntry(
              toStatus: ApplicationStatus.pending,
              changedByRole: AppRole.student,
              changedAt: DateTime(2026, 12, 20, 14, 30)),
          ...?history[applicationId],
        ],
      ));

  @override
  Future<Result<bool>> hasApplied({required String studentId, required String postingId}) async =>
      Success(applications.any((item) => item.id == Application.idOf(postingId, studentId)));

  ApplicationDraft? lastDraft;

  @override
  Future<Result<void>> apply(ApplicationDraft draft) => _write(() {
        lastDraft = draft;
        applications.add(sampleApplication(ApplicationStatus.pending,
            id: Application.idOf(draft.posting.id, draft.profile.userId), postingId: draft.posting.id));
      });

  @override
  Future<Result<void>> withdraw(Application application) =>
      _write(() => _setStatus(application, ApplicationStatus.withdrawn, AppRole.student, null));

  @override
  Future<Result<void>> changeStatus(Application application, ApplicationStatus to,
          {required String changedBy, String? note}) =>
      _write(() => _setStatus(application, to, AppRole.company, note));
}

Application sampleApplication(
  ApplicationStatus status, {
  String id = 'p1_u1',
  String postingId = 'p1',
  String studentName = 'Ali Veli',
}) =>
    Application(
      id: id,
      postingId: postingId,
      postingTitle: 'Mobil Uygulama Stajyeri',
      companyId: 'c1',
      companyName: 'Test Yazılım A.Ş.',
      studentId: 'u1',
      studentName: studentName,
      studentUniversity: 'Orta Doğu Teknik Üniversitesi',
      status: status,
      coverLetter: 'Flutter öğreniyorum.',
      createdAt: DateTime(2026, 12, 20),
    );
