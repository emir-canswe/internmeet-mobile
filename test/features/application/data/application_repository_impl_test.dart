import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/batch_writer.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/application/data/datasources/application_remote_data_source.dart';
import 'package:internmeet_mobile/features/application/data/repositories/application_repository_impl.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_draft.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_status.dart';
import 'package:internmeet_mobile/features/notification/data/repositories/notification_writer_impl.dart';
import 'package:internmeet_mobile/features/posting/data/models/posting_model.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_status.dart';
import 'package:mocktail/mocktail.dart';

import '../../posting/fake_posting_repository.dart';
import '../../student_cv/fake_cv_repository.dart';
import '../fake_application_repository.dart';

class _MockRemote extends Mock implements ApplicationRemoteDataSource {}

/// Sahte transaction: [documents]'tan okur, yazılanları [writes]'ta toplar. İşlem hata verirse
/// gerçekteki gibi hiçbir yazma kalmaz.
class _FakeTransactions implements TransactionRunner, TransactionScope {
  final documents = <String, Map<String, dynamic>>{};
  final writes = <String, Map<String, Object?>>{};
  Object? readError;

  @override
  Future<void> run(Future<void> Function(TransactionScope transaction) action) async {
    try {
      await action(this);
    } catch (_) {
      writes.clear();
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>?> get(String collectionPath, String docId) async {
    expect(writes, isEmpty, reason: 'Firestore\'da okumalar yazmalardan önce yapılmalıdır.');
    if (readError != null) throw readError!;
    return documents['$collectionPath/$docId'];
  }

  @override
  String set(String collectionPath, String? docId, Map<String, Object?> data, {bool merge = false}) {
    writes['$collectionPath/${docId ?? 'auto'}'] = data;
    return docId ?? 'auto';
  }

  @override
  void update(String collectionPath, String docId, Map<String, Object?> data) =>
      writes['$collectionPath/$docId'] = data;

  @override
  void delete(String collectionPath, String docId) => fail('Bu modül kayıt silmez.');
}

void main() {
  late _MockRemote remote;
  late _FakeTransactions transactions;
  late ApplicationRepositoryImpl repository;
  setUp(() {
    remote = _MockRemote();
    transactions = _FakeTransactions();
    transactions.documents['companies/c1'] = {'ownerId': 'owner1'};
    repository = ApplicationRepositoryImpl(remote, const NotificationWriterImpl(), transactions);
  });

  Failure? failureOf<T>(Result<T> result) => result.when(success: (_) => null, failure: (f) => f);

  void storePosting(Posting posting) => transactions.documents['internship_postings/p1'] = {
        ...postingInfoToFirestore(posting.info, companyName: posting.companyName),
        'companyId': posting.companyId,
        'companyName': posting.companyName,
        'status': posting.status.code,
        'acceptedCount': posting.acceptedCount,
      };

  void storeStatus(ApplicationStatus status) =>
      transactions.documents['applications/p1_u1'] = {'status': status.code};

  final writes = isA<Map<String, Object?>>();

  group('Başvurma (§6.1)', () {
    ApplicationDraft draft() => ApplicationDraft(
        posting: samplePosting(), profile: completeProfile, universityName: 'ODTÜ', coverLetter: '  ');

    test('beş yazma aynı anda yapılır (DB-03)', () async {
      storePosting(samplePosting());
      expect(failureOf(await repository.apply(draft())), isNull);
      final w = transactions.writes;
      expect(
          w.keys,
          unorderedEquals([
            'applications/p1_u1', 'applications/p1_u1/status_history/auto', 'internship_postings/p1', //
            'student_profiles/u1', 'notifications/auto',
          ]));
      expect(w['applications/p1_u1'], allOf(
        writes,
        containsPair('status', 'pending'),
        containsPair('studentName', 'Ali Veli'),
        containsPair('studentUniversity', 'ODTÜ'),
        containsPair('coverLetter', null),
      ));
      expect(w['applications/p1_u1/status_history/auto'], allOf(
        containsPair('fromStatus', null),
        containsPair('toStatus', 'pending'),
        containsPair('changedByRole', 'student'),
      ));
      // Kural öğrenciye yalnızca bu alanı artırma izni verir.
      expect(w['internship_postings/p1'], {'applicationCount': FieldValue.increment(1)});
      expect(w['student_profiles/u1'], containsPair('visibleToCompanyIds', FieldValue.arrayUnion(['c1'])));
      expect(w['notifications/auto'], allOf(
        containsPair('userId', 'owner1'),
        containsPair('type', 'new_application'),
        containsPair('relatedId', 'p1_u1'),
      ));
    });

    test('ilan bu arada dolduysa ya da kapandıysa hiçbir şey yazılmaz', () async {
      storePosting(samplePosting(acceptedCount: 3));
      expect(failureOf(await repository.apply(draft()))?.message, 'Bu ilan başvuruya kapalı.');
      transactions.readError = FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');
      expect(failureOf(await repository.apply(draft()))?.message, 'Bu ilan başvuruya kapalı.');
      expect(transactions.writes, isEmpty);
    });
  });

  group('Kabul etme (§6.3)', () {
    Future<Failure?> accept() async => failureOf(await repository.changeStatus(
        sampleApplication(ApplicationStatus.reviewing), ApplicationStatus.accepted, changedBy: 'owner1'));
    setUp(() => storeStatus(ApplicationStatus.reviewing));

    test('kontenjan doluysa kabul edilemez (T-APP-04, DB-02)', () async {
      storePosting(samplePosting(acceptedCount: 1, info: samplePostingInfo(quota: 1)));
      expect((await accept())?.message, 'Kontenjan dolu. Başvuru kabul edilemez.');
      expect(transactions.writes, isEmpty);
    });

    test('yer varsa sayaç artar, ilan açık kalır', () async {
      storePosting(samplePosting(acceptedCount: 1));
      expect(await accept(), isNull);
      expect(transactions.writes['internship_postings/p1'], containsPair('acceptedCount', 2));
      expect(transactions.writes['internship_postings/p1']!.keys, isNot(contains('status')));
      expect(transactions.writes.keys, isNot(contains('companies/c1')));
      expect(transactions.writes['applications/p1_u1'], containsPair('status', 'accepted'));
      expect(transactions.writes['notifications/auto'],
          allOf(containsPair('userId', 'u1'), containsPair('type', 'application_status')));
    });

    test('son kontenjan dolunca ilan kapanır, yayındaki ilan sayısı azalır (T-APP-05, POST-R6)', () async {
      storePosting(samplePosting(acceptedCount: 2));
      expect(await accept(), isNull);
      expect(transactions.writes['internship_postings/p1'], allOf(
        containsPair('acceptedCount', 3),
        containsPair('status', 'closed'),
        containsPair('closedReason', 'quota_full'),
      ));
      expect(transactions.writes['companies/c1'], containsPair('activePostingCount', FieldValue.increment(-1)));
    });

    test('şirketin zaten kapattığı ilanda durum ve sayaç yeniden yazılmaz', () async {
      storePosting(samplePosting(acceptedCount: 2, status: PostingStatus.closed));
      expect(await accept(), isNull);
      expect(transactions.writes['internship_postings/p1']!.keys, unorderedEquals(['acceptedCount', 'updatedAt']));
      expect(transactions.writes.keys, isNot(contains('companies/c1')));
    });
  });

  group('Durum değiştirme ve geri çekme', () {
    test('red: gerekçe geçmişe yazılır, ilana dokunulmaz (§6.2)', () async {
      storeStatus(ApplicationStatus.pending);
      await repository.changeStatus(sampleApplication(ApplicationStatus.pending), ApplicationStatus.rejected,
          changedBy: 'owner1', note: 'Uygun değil.');
      expect(transactions.writes['applications/p1_u1/status_history/auto'], allOf(
        containsPair('fromStatus', 'pending'),
        containsPair('toStatus', 'rejected'),
        containsPair('note', 'Uygun değil.'),
        containsPair('changedByRole', 'company'),
      ));
      expect(transactions.writes.keys, isNot(contains('internship_postings/p1')));
      expect(transactions.writes['notifications/auto']!['body'], contains('Reddedildi'));
    });

    test('durum bu arada değiştiyse işlem yapılmaz', () async {
      storeStatus(ApplicationStatus.withdrawn);
      final result = await repository.changeStatus(
          sampleApplication(ApplicationStatus.pending), ApplicationStatus.reviewing, changedBy: 'owner1');
      expect(failureOf(result), isA<ValidationFailure>());
      expect(transactions.writes, isEmpty);
    });

    test('geri çekme: şirkete bildirim gider, planlanmış mülakat iptal olur (§6.4)', () async {
      storeStatus(ApplicationStatus.interview);
      when(() => remote.fetchScheduledInterviewIds(applicationId: 'p1_u1', studentId: 'u1'))
          .thenAnswer((_) async => ['i1']);
      expect(failureOf(await repository.withdraw(sampleApplication(ApplicationStatus.interview))), isNull);
      expect(transactions.writes['applications/p1_u1'], containsPair('status', 'withdrawn'));
      // Kural öğrenciye mülakatta yalnızca bu iki alanı değiştirme izni verir.
      expect(transactions.writes['interviews/i1']!.keys, unorderedEquals(['status', 'updatedAt']));
      expect(transactions.writes['interviews/i1'], containsPair('status', 'cancelled'));
      expect(transactions.writes['notifications/auto'], containsPair('userId', 'owner1'));
    });
  });

  test('detay: başvuru ve geçmiş birleşir; hata Failure olur', () async {
    when(() => remote.watchById('p1_u1')).thenAnswer((_) => Stream.value((
          id: 'p1_u1',
          data: {'status': 'reviewing', 'studentName': 'Ali Veli'},
        )));
    when(() => remote.watchHistory('p1_u1')).thenAnswer((_) => Stream.value([
          (id: 'h1', data: {'fromStatus': null, 'toStatus': 'pending', 'changedByRole': 'student'}),
          (id: 'h2', data: {'fromStatus': 'pending', 'toStatus': 'reviewing', 'changedByRole': 'company'}),
        ]));
    final detail = await repository.watchDetail('p1_u1').first;
    expect(detail.application.status, ApplicationStatus.reviewing);
    expect(detail.history.map((entry) => entry.toStatus), [ApplicationStatus.pending, ApplicationStatus.reviewing]);
    expect(detail.history.last.changedByRole, AppRole.company);

    when(() => remote.watchOfStudent('u1'))
        .thenAnswer((_) => Stream.error(FirebaseException(plugin: 'cloud_firestore', code: 'unavailable')));
    await expectLater(repository.watchOfStudent('u1'), emitsError(isA<NetworkFailure>()));
  });
}
