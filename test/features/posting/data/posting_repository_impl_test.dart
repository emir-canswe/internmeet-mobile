import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/batch_writer.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_status.dart';
import 'package:internmeet_mobile/features/notification/data/repositories/notification_writer_impl.dart';
import 'package:internmeet_mobile/features/posting/data/datasources/posting_remote_data_source.dart';
import 'package:internmeet_mobile/features/posting/data/datasources/saved_posting_remote_data_source.dart';
import 'package:internmeet_mobile/features/posting/data/models/posting_model.dart';
import 'package:internmeet_mobile/features/posting/data/repositories/posting_repository_impl.dart';
import 'package:internmeet_mobile/features/posting/data/repositories/saved_posting_repository_impl.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/internship_type.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_filter.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_info.dart';
import 'package:internmeet_mobile/core/utils/list_page.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_status.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/saved_posting.dart';
import 'package:internmeet_mobile/features/user_management/data/datasources/audit_log_remote_data_source.dart';
import 'package:internmeet_mobile/features/user_management/data/repositories/audit_log_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../company/fake_company_repository.dart';
import '../fake_posting_repository.dart';

class _MockRemote extends Mock implements PostingRemoteDataSource {}

class _MockSavedRemote extends Mock implements SavedPostingRemoteDataSource {}

class _MockAuditLogRemote extends Mock implements AuditLogRemoteDataSource {}

class _RecordingBatch implements BatchWriter {
  final writes = <String, Map<String, Object?>>{};
  final deletes = <String>[];
  int commits = 0;

  @override
  String set(String collectionPath, String? docId, Map<String, Object?> data, {bool merge = false}) {
    writes['$collectionPath/${docId ?? 'auto'}'] = data;
    return docId ?? 'auto';
  }

  @override
  void update(String collectionPath, String docId, Map<String, Object?> data) =>
      writes['$collectionPath/$docId'] = data;

  @override
  void delete(String collectionPath, String docId) => deletes.add('$collectionPath/$docId');

  @override
  Future<void> commit() async => commits++;
}

PostingDocument _document(Posting posting) => (
      id: posting.id,
      data: <String, dynamic>{
        ...postingInfoToFirestore(posting.info, companyName: posting.companyName),
        'companyId': posting.companyId,
        'companyName': posting.companyName,
        'status': posting.status.code,
        'createdBy': posting.createdBy,
        'closedReason': posting.closedReason?.code,
        'acceptedCount': posting.acceptedCount,
        'applicationCount': posting.applicationCount,
        'publishedAt': Timestamp.fromDate(posting.publishedAt!),
      },
    );

void main() {
  late _MockRemote remote;
  late _RecordingBatch batch;
  late PostingRepositoryImpl repository;
  setUp(() {
    remote = _MockRemote();
    batch = _RecordingBatch();
    repository =
        PostingRepositoryImpl(remote, const NotificationWriterImpl(), AuditLogRepositoryImpl(_MockAuditLogRemote()), () => batch);
  });

  Failure? failureOf<T>(Result<T> result) => result.when(success: (_) => null, failure: (f) => f);
  T valueOf<T>(Result<T> result) => result.when(success: (v) => v, failure: (f) => fail(f.message));

  void stored(Posting posting) =>
      when(() => remote.fetchById(posting.id)).thenAnswer((_) async => _document(posting));

  const postingPath = 'internship_postings/p1';
  final increment = FieldValue.increment(1);
  final decrement = FieldValue.increment(-1);

  group('Yazma', () {
    test('yayında oluşturma: ilan + sayaç aynı batch\'te, sayaçlar 0 (POST-R1, POST-R3)', () async {
      final result = await repository.create(samplePostingInfo(),
          company: sampleCompany(CompanyStatus.approved), createdBy: 'owner1', publish: true);
      expect(failureOf(result), isNull);
      expect(batch.commits, 1);
      final posting = batch.writes['internship_postings/auto']!;
      expect(posting, containsPair('status', 'published'));
      expect(posting, containsPair('acceptedCount', 0));
      expect(posting, containsPair('applicationCount', 0));
      expect(posting, containsPair('companyName', 'Test Yazılım A.Ş.'));
      expect(posting, containsPair('publishedAt', FieldValue.serverTimestamp()));
      expect(posting['searchKeywords'], containsAll(<String>['mobil', 'stajyeri', 'yazılım']));
      expect(batch.writes['companies/c1'], containsPair('activePostingCount', increment));
    });

    test('taslakta sayaç değişmez', () async {
      await repository.create(samplePostingInfo(),
          company: sampleCompany(CompanyStatus.pending), createdBy: 'owner1', publish: false);
      expect(batch.writes.keys, ['internship_postings/auto']);
      expect(batch.writes['internship_postings/auto'], containsPair('status', 'draft'));
      expect(batch.writes['internship_postings/auto']!.keys, isNot(contains('publishedAt')));
    });

    test('düzenleme durum ve sayaç alanlarını yazmaz', () async {
      await repository.update(samplePosting(), samplePostingInfo(title: 'Yeni Başlık'), publish: false);
      expect(batch.writes.keys, [postingPath]);
      final keys = batch.writes[postingPath]!.keys;
      expect(keys, isNot(contains('status')));
      expect(keys, isNot(contains('acceptedCount')));
      expect(batch.writes[postingPath]!['searchKeywords'], contains('yeni'));
    });

    test('düzenleyip yayınlama ve yayına alma sayacı artırır', () async {
      final draft = samplePosting(status: PostingStatus.draft);
      stored(draft);
      await repository.update(draft, draft.info, publish: true);
      expect(batch.writes[postingPath], containsPair('status', 'published'));
      expect(batch.writes['companies/c1'], containsPair('activePostingCount', increment));
      batch.writes.clear();
      await repository.publish(draft);
      expect(batch.writes[postingPath], allOf(containsPair('status', 'published'), containsPair('closedReason', null)));
      expect(batch.writes['companies/c1'], containsPair('activePostingCount', increment));
    });

    test('kapatma sayacı azaltır', () async {
      stored(samplePosting());
      await repository.close(samplePosting());
      expect(batch.writes[postingPath], allOf(containsPair('status', 'closed'), containsPair('closedReason', 'by_company')));
      expect(batch.writes['companies/c1'], containsPair('activePostingCount', decrement));
    });

    test('ilan bu arada değiştiyse hiçbir şey yazılmaz', () async {
      stored(samplePosting(status: PostingStatus.closed));
      expect(failureOf(await repository.close(samplePosting())), isA<ValidationFailure>());
      expect(batch.commits, 0);
    });

    test('silme: yeni başvuru geldiyse silinmez; yayındaki ilanda sayaç azalır (POST-R9)', () async {
      stored(samplePosting(applicationCount: 1));
      expect(failureOf(await repository.delete(samplePosting())), isA<ValidationFailure>());
      expect(batch.deletes, isEmpty);
      stored(samplePosting());
      expect(failureOf(await repository.delete(samplePosting())), isNull);
      expect(batch.deletes, [postingPath]);
      expect(batch.writes['companies/c1'], containsPair('activePostingCount', decrement));
    });

    test('kariyer merkezi kaldırınca ilan + sayaç + bildirim + işlem kaydı birlikte (POST-R10)', () async {
      stored(samplePosting());
      await repository.removeByCareerCenter(samplePosting(), actorId: 'k1', actorRole: AppRole.careerCenter);
      expect(batch.commits, 1);
      // Kural yalnızca bu üç alana izin verir.
      expect(batch.writes[postingPath]!.keys, unorderedEquals(['status', 'closedReason', 'updatedAt']));
      expect(batch.writes[postingPath], containsPair('closedReason', 'by_career_center'));
      expect(batch.writes['companies/c1'], containsPair('activePostingCount', decrement));
      expect(batch.writes['notifications/auto'],
          allOf(containsPair('userId', 'owner1'), containsPair('relatedId', 'p1'), containsPair('createdBy', 'k1')));
      expect(batch.writes['audit_logs/auto'],
          allOf(containsPair('action', 'posting.removed'), containsPair('targetId', 'p1')));
    });

    test('kayıtlı ilanın doküman ID\'si ilanın ID\'sidir (POST-R12)', () async {
      final saved = SavedPostingRepositoryImpl(_MockSavedRemote(), () => batch);
      await saved.save('o1', SavedPosting.of(samplePosting()));
      expect(batch.writes['users/o1/saved_postings/p1'], containsPair('postingTitle', 'Mobil Uygulama Stajyeri'));
      await saved.remove('o1', 'p1');
      expect(batch.deletes, ['users/o1/saved_postings/p1']);
    });
  });

  group('Liste', () {
    /// Sorgu sonuçlarını sırayla verir; istenen cursor'ları kaydeder.
    List<Object?> pages(List<PostingDocuments> results) {
      final cursors = <Object?>[];
      when(() => remote.fetchPublished(
            keyword: any(named: 'keyword'),
            cityId: any(named: 'cityId'),
            sectorId: any(named: 'sectorId'),
            workMode: any(named: 'workMode'),
            cursor: any(named: 'cursor'),
            limit: any(named: 'limit'),
          )).thenAnswer((invocation) async {
        cursors.add(invocation.namedArguments[#cursor]);
        return results[cursors.length - 1];
      });
      return cursors;
    }

    List<PostingDocument> documents(String prefix, int count, {PostingInfoBuilder? info}) => [
          for (var i = 0; i < count; i++)
            _document(samplePosting(id: '$prefix$i', info: (info ?? samplePostingInfo.call)())),
        ];

    test('süresi dolanlar elenir, sayfa dolana kadar okunur (POST-R7, POST-R11)', () async {
      final old = documents('eski', 20,
          info: () => samplePostingInfo(deadline: DateTime.now().subtract(const Duration(days: 1))));
      final cursors = pages([
        (documents: old, cursor: 'c1'),
        (documents: documents('yeni', 20), cursor: 'c2'),
      ]);
      final ListPage<Posting> page = valueOf(await repository.getPublished(const PostingFilter()));
      expect(cursors, [null, 'c1']);
      expect(page.items, hasLength(20));
      expect(page.items.first.id, 'yeni0');
      expect(page.nextCursor, 'c2');
    });

    test('staj türü ve ikinci kelime istemcide elenir, ilk kelime sorguya gider', () async {
      pages([
        (
          documents: [
            _document(samplePosting(id: 'uygun', title: 'Flutter Stajyeri')),
            _document(samplePosting(id: 'baska', title: 'Flutter Uzmanı')),
            _document(samplePosting(
                id: 'gonullu',
                info: samplePostingInfo(title: 'Flutter Stajyeri', internshipType: InternshipType.voluntary))),
          ],
          cursor: null,
        ),
      ]);
      final page = valueOf(await repository.getPublished(
          const PostingFilter(keyword: 'FLUTTER stajyeri', internshipType: InternshipType.mandatory)));
      expect(page.items.map((posting) => posting.id), ['uygun']);
      expect(page.nextCursor, isNull);
      verify(() => remote.fetchPublished(keyword: 'flutter', limit: 20)).called(1);
    });

    test('kelime içermeyen arama boş döner', () async {
      expect(valueOf(await repository.getPublished(const PostingFilter(keyword: '?!'))).items, isEmpty);
    });

    test('bağlantı yoksa NetworkFailure', () async {
      when(() => remote.fetchPublished(limit: any(named: 'limit')))
          .thenThrow(FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'));
      expect(failureOf(await repository.getPublished(const PostingFilter())), isA<NetworkFailure>());
    });
  });

  test('okunan doküman entity\'ye çevrilir', () async {
    final posting = samplePosting(
        status: PostingStatus.closed,
        closedReason: PostingClosedReason.quotaFull,
        acceptedCount: 3,
        applicationCount: 5);
    stored(posting);
    expect(valueOf(await repository.getById('p1')), posting);
  });
}

typedef PostingInfoBuilder = PostingInfo Function();
