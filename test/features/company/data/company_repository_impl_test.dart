import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/batch_writer.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/company/data/datasources/company_remote_data_source.dart';
import 'package:internmeet_mobile/features/company/data/models/company_model.dart';
import 'package:internmeet_mobile/features/company/data/repositories/company_repository_impl.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_review.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_status.dart';
import 'package:internmeet_mobile/features/notification/data/repositories/notification_writer_impl.dart';
import 'package:internmeet_mobile/features/user_management/data/datasources/audit_log_remote_data_source.dart';
import 'package:internmeet_mobile/features/user_management/data/repositories/audit_log_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../fake_company_repository.dart';

class _MockRemote extends Mock implements CompanyRemoteDataSource {}

class _MockAuditLogRemote extends Mock implements AuditLogRemoteDataSource {}

/// Yazılanları saklar; [commits] bütün işlemlerin tek seferde gönderildiğini gösterir.
class _RecordingBatch implements BatchWriter {
  final writes = <String, Map<String, Object?>>{};
  int commits = 0;
  Object? commitError;

  @override
  String set(String collectionPath, String? docId, Map<String, Object?> data, {bool merge = false}) {
    final id = docId ?? 'auto';
    writes['$collectionPath/$id'] = data;
    return id;
  }

  @override
  void update(String collectionPath, String docId, Map<String, Object?> data) =>
      writes['$collectionPath/$docId'] = data;

  @override
  void delete(String collectionPath, String docId) => fail('Bu modül kayıt silmez.');

  @override
  Future<void> commit() async {
    if (commitError != null) throw commitError!;
    commits++;
  }
}

void main() {
  late _MockRemote remote;
  late _RecordingBatch batch;
  late CompanyRepositoryImpl repository;
  setUp(() {
    remote = _MockRemote();
    batch = _RecordingBatch();
    repository = CompanyRepositoryImpl(remote, const NotificationWriterImpl(), AuditLogRepositoryImpl(_MockAuditLogRemote()), () => batch);
  });

  Failure? failureOf<T>(Result<T> result) => result.when(success: (_) => null, failure: (f) => f);

  void stored(Company company) => when(() => remote.fetchById(company.id)).thenAnswer((_) async => (
        id: company.id,
        data: <String, dynamic>{
          ...companyInfoToFirestore(company.info),
          'status': company.status.code,
          'ownerId': company.ownerId,
        },
      ));

  void postings(Map<String, Map<String, dynamic>> docs) => when(() => remote.fetchPostings('c1'))
      .thenAnswer((_) async => [for (final entry in docs.entries) (id: entry.key, data: entry.value)]);

  test('oluşturma: şirket, yetkili ve kullanıcı aynı batch\'te (T-COMP-01, COMP-R1)', () async {
    expect(failureOf(await repository.create(ownerId: 'u1', memberTitle: ' İK Uzmanı ', info: sampleInfo())), isNull);
    expect(batch.commits, 1);
    expect(batch.writes.keys, ['companies/auto', 'company_members/auto_u1', 'users/u1']);

    final company = batch.writes['companies/auto']!;
    expect(company, containsPair('status', 'pending'));
    expect(company, containsPair('ownerId', 'u1'));
    expect(company, containsPair('activePostingCount', 0));
    expect(company.keys, isNot(contains('reviewedBy')));
    expect(batch.writes['company_members/auto_u1'], allOf(
      containsPair('memberRole', 'owner'),
      containsPair('title', 'İK Uzmanı'),
      containsPair('companyId', 'auto'),
    ));
    expect(batch.writes['users/u1'], containsPair('companyId', 'auto'));
  });

  group('Kariyer merkezi kararı', () {
    final company = sampleCompany(CompanyStatus.pending);

    test('onay, bildirim ve işlem kaydı aynı batch\'te (T-COMP-04, COMP-R4)', () async {
      stored(company);
      final result = await repository.review(
          CompanyReview.approve(company: company, reviewerId: 'k1', reviewerRole: AppRole.careerCenter));
      expect(failureOf(result), isNull);
      expect(batch.commits, 1);
      expect(batch.writes['companies/c1'], allOf(
        containsPair('status', 'approved'),
        containsPair('reviewedBy', 'k1'),
        containsPair('rejectionReason', null),
      ));
      expect(batch.writes['notifications/auto'], allOf(
        containsPair('userId', 'owner1'),
        containsPair('type', 'company_review'),
        containsPair('isRead', false),
        containsPair('createdBy', 'k1'),
      ));
      expect(batch.writes['audit_logs/auto'], allOf(
        containsPair('action', 'company.approved'),
        containsPair('actorRole', 'career_center'),
        containsPair('targetType', 'company'),
        containsPair('targetId', 'c1'),
      ));
    });

    test('red gerekçesi şirkete, bildirime ve işlem kaydına yazılır (COMP-R5)', () async {
      stored(company);
      await repository.review(CompanyReview.reject(
          company: company, reviewerId: 'k1', reviewerRole: AppRole.careerCenter, reason: 'Vergi no hatalı.'));
      expect(batch.writes['companies/c1'],
          allOf(containsPair('status', 'rejected'), containsPair('rejectionReason', 'Vergi no hatalı.')));
      expect(batch.writes['notifications/auto']!['body'], contains('Vergi no hatalı.'));
      expect(batch.writes['audit_logs/auto'], containsPair('action', 'company.rejected'));
      expect(batch.writes['audit_logs/auto']!['details'], containsPair('reason', 'Vergi no hatalı.'));
    });

    test('bu arada başkası karar verdiyse ikinci karar yazılmaz', () async {
      stored(sampleCompany(CompanyStatus.approved));
      final result = await repository.review(
          CompanyReview.approve(company: company, reviewerId: 'k2', reviewerRole: AppRole.careerCenter));
      expect(failureOf(result)?.message, 'Bu şirket daha önce incelenmiş.');
      expect(batch.writes, isEmpty);
    });

    test('batch yazılamazsa Failure döner', () async {
      stored(company);
      batch.commitError = FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
      final result = await repository.review(
          CompanyReview.approve(company: company, reviewerId: 'k1', reviewerRole: AppRole.careerCenter));
      expect(failureOf(result), isA<NetworkFailure>());
    });
  });

  group('Güncelleme', () {
    test('reddedilen şirket yeniden onaya gider; onaylı şirketin durumu yazılmaz (COMP-R3, COMP-R6)', () async {
      await repository.update(sampleCompany(CompanyStatus.rejected), sampleInfo(taxNumber: '9876543210'));
      expect(batch.writes['companies/c1'], containsPair('status', 'pending'));

      await repository.update(sampleCompany(CompanyStatus.approved), sampleInfo(taxNumber: '9876543210'));
      expect(batch.writes['companies/c1']!.keys, isNot(contains('status')));
      verifyNever(() => remote.fetchPostings(any())); // ad, sektör ve şehir değişmedi
    });

    test('ad bütün ilanlarda, şehir yalnızca eski şehri taşıyan ilanlarda değişir (COMP-R7)', () async {
      postings({
        'p1': {'title': 'Flutter Stajyeri', 'cityId': '06', 'sectorId': 'sec_software'},
        'p2': {'cityId': '35', 'sectorId': 'sec_finance'},
      });
      final info = sampleInfo(name: 'Yeni Ad', city: ('34', 'İstanbul'));
      expect(failureOf(await repository.update(sampleCompany(CompanyStatus.approved), info)), isNull);
      expect(batch.commits, 1);
      expect(batch.writes['internship_postings/p1'],
          allOf(containsPair('companyName', 'Yeni Ad'),
              containsPair('searchKeywords', ['flutter', 'stajyeri', 'yeni', 'ad']), containsPair('cityId', '34'), containsPair('cityName', 'İstanbul')));
      expect(batch.writes['internship_postings/p2']!.keys, unorderedEquals(['companyName', 'searchKeywords', 'updatedAt']));
    });

    test('değişmesi gerekmeyen ilana yazılmaz', () async {
      postings({
        'p2': {'cityId': '35', 'sectorId': 'sec_software'},
      });
      await repository.update(sampleCompany(CompanyStatus.approved), sampleInfo(city: ('34', 'İstanbul')));
      expect(batch.writes.keys, ['companies/c1']);
    });
  });

  test('okunan doküman entity\'ye çevrilir; dinleme hatası Failure olur', () async {
    final company = sampleCompany(CompanyStatus.rejected);
    when(() => remote.watchByStatus('rejected', limit: 20)).thenAnswer((_) => Stream.value([
          (id: 'c1', data: {
            ...companyInfoToFirestore(company.info),
            'status': 'rejected',
            'ownerId': 'owner1',
            'rejectionReason': 'Vergi numarası hatalı.',
            'activePostingCount': 0,
            'createdAt': Timestamp.fromDate(DateTime(2026, 12, 20)),
          }),
        ]));
    expect(await repository.watchByStatus(CompanyStatus.rejected, limit: 20).first, [company]);

    when(() => remote.watchById('c1'))
        .thenAnswer((_) => Stream.error(FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied')));
    await expectLater(repository.watchById('c1'), emitsError(isA<PermissionFailure>()));
  });
}
