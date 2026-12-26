import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/core/utils/search_keyword_builder.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_status.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_filter.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_status.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/saved_posting.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/work_mode.dart';
import 'package:internmeet_mobile/features/posting/domain/services/posting_validators.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/change_posting_status_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/create_posting_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/delete_posting_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/get_posting_by_id_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/remove_posting_by_career_center_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/toggle_saved_posting_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/update_posting_use_case.dart';

import '../../company/fake_company_repository.dart';
import '../fake_posting_repository.dart';

void main() {
  final approved = sampleCompany(CompanyStatus.approved);
  final pending = sampleCompany(CompanyStatus.pending);
  final yesterday = DateTime.now().subtract(const Duration(days: 1));

  late FakePostingRepository repository;
  setUp(() => repository = FakePostingRepository());

  Failure? failureOf<T>(Result<T> result) => result.when(success: (_) => null, failure: (f) => f);

  test('başvuruya açık mı? (T-POST-01, POST-R5)', () {
    expect(samplePosting().isOpenForApplication, isTrue);
    expect(samplePosting(acceptedCount: 3).isOpenForApplication, isFalse, reason: 'kontenjan dolu');
    expect(samplePosting(info: samplePostingInfo(deadline: yesterday)).isOpenForApplication, isFalse,
        reason: 'süre geçmiş');
    expect(samplePosting(status: PostingStatus.draft).isOpenForApplication, isFalse, reason: 'taslak');
    expect(samplePosting(status: PostingStatus.closed).isOpenForApplication, isFalse, reason: 'kapalı');
  });

  test('arama kelimeleri Türkçe küçük harfe çevrilir (T-POST-02, POST-R4)', () {
    expect(SearchKeywordBuilder.build('Flutter Stajyeri', 'İnci Yazılım'),
        ['flutter', 'stajyeri', 'inci', 'yazılım']);
    expect(SearchKeywordBuilder.build('IŞIK / Işık (Test)', 'Test A.Ş.'), ['ışık', 'test', 'a', 'ş']);
    expect(SearchKeywordBuilder.wordsOf(' ?! '), isEmpty);
  });

  group('Doğrulama (§8)', () {
    test('alan sınırları', () {
      expect(PostingValidators.info(samplePostingInfo()), isNull);
      expect(PostingValidators.title('Staj'), isNotNull);
      expect(PostingValidators.description('a' * 49), isNotNull);
      for (final invalid in ['', 'abc', '1', '53']) {
        expect(PostingValidators.durationWeeks(invalid), isNotNull, reason: invalid);
      }
      for (final invalid in ['0', '101', '-1', '1.5']) {
        expect(PostingValidators.quota(invalid), isNotNull, reason: invalid);
      }
    });

    test('son başvuru: yarından 6 ay sonrasına kadar', () {
      final now = DateTime(2026, 8, 31, 15);
      String? check(DateTime day, {DateTime? current}) =>
          PostingValidators.deadline(PostingValidators.endOfDay(day), now: now, current: current);
      expect(check(DateTime(2026, 8, 31)), 'Son başvuru tarihi bugünden sonra olmalıdır.');
      expect(check(DateTime(2026, 9, 1)), isNull);
      expect(check(DateTime(2027, 2, 28)), isNull);
      expect(check(DateTime(2027, 3, 1)), isNotNull);
      expect(PostingValidators.deadline(null), isNotNull);
      // Yayındaki ilanın son günü bugünse tarih değiştirilmeden düzenlenebilir.
      final today = PostingValidators.endOfDay(DateTime(2026, 8, 31));
      expect(check(today, current: today), isNull);
    });
  });

  group('Oluşturma ve düzenleme', () {
    Future<Failure?> create({bool publish = true, bool isApproved = true, int durationWeeks = 8}) async =>
        failureOf(await CreatePostingUseCase(repository)(CreatePostingParams(
          company: isApproved ? approved : pending,
          createdBy: 'owner1',
          info: samplePostingInfo(durationWeeks: durationWeeks),
          publish: publish,
        )));

    test('onaysız şirket yayınlayamaz ama taslak kaydeder (POST-R2)', () async {
      expect(await create(isApproved: false), isA<PermissionFailure>());
      expect(repository.postings, isEmpty);
      expect(await create(isApproved: false, publish: false), isNull);
      expect(repository.postings.single.status, PostingStatus.draft);
    });

    test('geçersiz ilan kaydedilmez', () async {
      expect(await create(durationWeeks: 1), isA<ValidationFailure>());
      expect(repository.postings, isEmpty);
    });

    test('kontenjan kabul edilen sayısının altına inemez (T-POST-03, POST-R8)', () async {
      final posting = samplePosting(acceptedCount: 2);
      repository.postings.add(posting);
      Future<Failure?> update(int quota) async => failureOf(await UpdatePostingUseCase(repository)(
          UpdatePostingParams(posting: posting, company: approved, info: samplePostingInfo(quota: quota))));
      expect(await update(1), isA<ValidationFailure>());
      expect(repository.postings.single.info.quota, 3);
      expect(await update(2), isNull);
    });
  });

  group('Yayınlama, kapatma, silme', () {
    Future<Failure?> change(Posting posting, {bool publish = true, bool isApproved = true}) async {
      repository.postings.add(posting);
      return failureOf(await ChangePostingStatusUseCase(repository)(ChangePostingStatusParams(
          posting: posting, company: isApproved ? approved : pending, publish: publish)));
    }

    test('uygun ilan yayına girer, kapatılır', () async {
      expect(await change(samplePosting(status: PostingStatus.draft)), isNull);
      expect(repository.postings.single.isPublished, isTrue);
      repository.postings.clear();
      expect(await change(samplePosting(), publish: false), isNull);
      expect(repository.postings.single.closedReason, PostingClosedReason.byCompany);
    });

    test('yayınlanamayacak ilanlar', () async {
      const closed = PostingStatus.closed;
      expect(await change(samplePosting(status: closed), isApproved: false), isA<PermissionFailure>());
      expect(
          await change(samplePosting(status: closed, closedReason: PostingClosedReason.byCareerCenter)),
          isA<PermissionFailure>());
      expect(await change(samplePosting(status: closed, info: samplePostingInfo(deadline: yesterday))),
          isA<ValidationFailure>());
      expect(await change(samplePosting(status: closed, acceptedCount: 3)), isA<ValidationFailure>());
      expect(await change(samplePosting()), isA<ValidationFailure>());
      expect(repository.postings.where((posting) => posting.isPublished), hasLength(1)); // zaten yayında olan
    });

    test('başvurusu olan ilan silinemez (T-POST-04, POST-R9)', () async {
      final applied = samplePosting(applicationCount: 1);
      repository.postings.add(applied);
      expect(failureOf(await DeletePostingUseCase(repository)(applied)), isA<ValidationFailure>());
      expect(repository.postings, [applied]);
      final empty = samplePosting(id: 'p2');
      repository.postings.add(empty);
      expect(failureOf(await DeletePostingUseCase(repository)(empty)), isNull);
      expect(repository.postings, [applied]);
    });

    test('kariyer merkezi yalnızca yayındaki ilanı kaldırır (FR-POST-07)', () async {
      Future<Failure?> remove(Posting posting) async =>
          failureOf(await RemovePostingByCareerCenterUseCase(repository)(
              RemovePostingParams(posting: posting, actorId: 'k1', actorRole: AppRole.careerCenter)));
      final posting = samplePosting();
      repository.postings.add(posting);
      expect(await remove(posting), isNull);
      expect(repository.postings.single.isRemovedByCareerCenter, isTrue);
      expect(await remove(repository.postings.single), isA<ValidationFailure>());
    });
  });

  test('kaydet iki kez çalışınca kayıt kalmaz (T-POST-07, POST-R12)', () async {
    final saved = FakeSavedPostingRepository();
    final posting = SavedPosting.of(samplePosting());
    for (final expected in [1, 0]) {
      await ToggleSavedPostingUseCase(saved)(ToggleSavedPostingParams(
          userId: 'o1', posting: posting, isSaved: saved.saved.containsKey(posting.postingId)));
      expect(saved.saved, hasLength(expected));
    }
  });

  test('kapalı ya da silinmiş ilan "bulunamadı" der', () async {
    for (final failure in const [PermissionFailure(), NotFoundFailure()]) {
      repository.nextFailure = failure;
      expect(failureOf(await GetPostingByIdUseCase(repository)('p1'))?.message,
          'İlan bulunamadı veya yayından kaldırıldı.');
    }
  });

  test('filtre: seçim kaldırma ve sayma', () {
    const filter = PostingFilter(keyword: 'flutter', workMode: WorkMode.remote);
    expect(filter.activeCount, 1);
    expect(filter.without(WorkMode.remote), const PostingFilter(keyword: 'flutter'));
    expect(filter.without('flutter'), const PostingFilter(workMode: WorkMode.remote));
    expect(const PostingFilter().withKeyword('  ').isEmpty, isTrue);
  });
}
