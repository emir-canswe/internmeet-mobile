import 'dart:async';

import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/core/utils/turkish_text.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/internship_type.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_filter.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_info.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_page.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_status.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/saved_posting.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/work_mode.dart';
import 'package:internmeet_mobile/features/posting/domain/repositories/posting_repository.dart';
import 'package:internmeet_mobile/features/posting/domain/repositories/saved_posting_repository.dart';

/// Bellekte çalışan sahte repository; sayfalama gerçekteki gibi 20'şerdir.
class FakePostingRepository implements PostingRepository {
  FakePostingRepository([List<Posting> postings = const []]) : postings = [...postings];

  final List<Posting> postings;
  Failure? nextFailure;
  final _changes = StreamController<void>.broadcast();

  Posting byId(String id) => postings.firstWhere((posting) => posting.id == id);

  Future<Result<T>> _result<T>(T Function() read) async =>
      nextFailure == null ? Success(read()) : Error(nextFailure!);

  Future<Result<void>> _write(void Function() action) => _result(() {
        action();
        _changes.add(null);
      });

  void _replace(Posting old, {PostingInfo? info, PostingStatus? status, PostingClosedReason? closedReason}) =>
      postings[postings.indexWhere((posting) => posting.id == old.id)] = Posting(
        id: old.id,
        companyId: old.companyId,
        companyName: old.companyName,
        info: info ?? old.info,
        status: status ?? old.status,
        createdBy: old.createdBy,
        closedReason: status == null ? old.closedReason : closedReason,
        acceptedCount: old.acceptedCount,
        applicationCount: old.applicationCount,
        publishedAt: old.publishedAt,
      );

  @override
  Future<Result<PostingPage>> getPublished(PostingFilter filter, {Object? cursor}) => _result(() {
        final found = postings
            .where((posting) =>
                posting.isPublished &&
                (filter.city == null || posting.info.cityId == filter.city!.id) &&
                (filter.sector == null || posting.info.sectorId == filter.sector!.id) &&
                (filter.workMode == null || posting.info.workMode == filter.workMode) &&
                (filter.internshipType == null || posting.info.internshipType == filter.internshipType) &&
                TurkishText.contains('${posting.info.title} ${posting.companyName}', filter.keyword))
            .toList();
        final start = cursor as int? ?? 0;
        final end = start + 20;
        return PostingPage(found.skip(start).take(20).toList(), nextCursor: end < found.length ? end : null);
      });

  @override
  Future<Result<Posting>> getById(String postingId) => _result(() => byId(postingId));

  @override
  Future<Result<List<Posting>>> getPublishedOfCompany(String companyId) =>
      _result(() => postings.where((posting) => posting.isPublished).toList());

  @override
  Stream<List<Posting>> watchOfCompany(String companyId) async* {
    yield [...postings];
    yield* _changes.stream.map((_) => [...postings]);
  }

  @override
  Future<Result<void>> create(PostingInfo info,
          {required Company company, required String createdBy, required bool publish}) =>
      _write(() => postings.add(Posting(
            id: 'new',
            companyId: company.id,
            companyName: company.info.name,
            info: info,
            status: publish ? PostingStatus.published : PostingStatus.draft,
            createdBy: createdBy,
          )));

  @override
  Future<Result<void>> update(Posting posting, PostingInfo info, {required bool publish}) =>
      _write(() => _replace(posting, info: info, status: publish ? PostingStatus.published : null));

  @override
  Future<Result<void>> publish(Posting posting) =>
      _write(() => _replace(posting, status: PostingStatus.published));

  @override
  Future<Result<void>> close(Posting posting) => _write(
      () => _replace(posting, status: PostingStatus.closed, closedReason: PostingClosedReason.byCompany));

  @override
  Future<Result<void>> delete(Posting posting) =>
      _write(() => postings.removeWhere((other) => other.id == posting.id));

  @override
  Future<Result<void>> removeByCareerCenter(Posting posting,
          {required String actorId, required AppRole actorRole}) =>
      _write(() =>
          _replace(posting, status: PostingStatus.closed, closedReason: PostingClosedReason.byCareerCenter));
}

class FakeSavedPostingRepository implements SavedPostingRepository {
  final saved = <String, SavedPosting>{};
  Failure? nextFailure;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<SavedPosting>> watch(String userId) async* {
    yield saved.values.toList();
    yield* _changes.stream.map((_) => saved.values.toList());
  }

  Future<Result<void>> _write(void Function() action) async {
    if (nextFailure != null) return Error(nextFailure!);
    action();
    _changes.add(null);
    return const Success(null);
  }

  @override
  Future<Result<void>> save(String userId, SavedPosting posting) =>
      _write(() => saved[posting.postingId] = posting);

  @override
  Future<Result<void>> remove(String userId, String postingId) => _write(() => saved.remove(postingId));
}

// ---------- Örnek veriler ----------

PostingInfo samplePostingInfo({
  String title = 'Mobil Uygulama Stajyeri',
  (String, String) city = ('06', 'Ankara'),
  WorkMode workMode = WorkMode.hybrid,
  InternshipType internshipType = InternshipType.mandatory,
  int durationWeeks = 8,
  int quota = 3,
  DateTime? deadline,
}) {
  final day = deadline ?? DateTime.now().add(const Duration(days: 20));
  return PostingInfo(
    title: title,
    description: 'Flutter ile mobil uygulama geliştiren ekibimize katılacak stajyer arıyoruz.',
    sectorId: 'sec_software',
    sectorName: 'Yazılım',
    cityId: city.$1,
    cityName: city.$2,
    workMode: workMode,
    internshipType: internshipType,
    durationWeeks: durationWeeks,
    quota: quota,
    deadline: deadline ?? DateTime(day.year, day.month, day.day, 23, 59, 59),
    skillIds: const ['skl_flutter'],
    skillNames: const ['Flutter'],
  );
}

Posting samplePosting({
  String id = 'p1',
  String title = 'Mobil Uygulama Stajyeri',
  String companyName = 'Test Yazılım A.Ş.',
  PostingStatus status = PostingStatus.published,
  PostingClosedReason? closedReason,
  int acceptedCount = 0,
  int applicationCount = 0,
  PostingInfo? info,
}) =>
    Posting(
      id: id,
      companyId: 'c1',
      companyName: companyName,
      info: info ?? samplePostingInfo(title: title),
      status: status,
      createdBy: 'owner1',
      closedReason: closedReason,
      acceptedCount: acceptedCount,
      applicationCount: applicationCount,
      publishedAt: DateTime(2026, 12, 20),
    );
