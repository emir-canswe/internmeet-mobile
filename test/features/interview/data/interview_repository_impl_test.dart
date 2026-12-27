import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_status.dart';
import 'package:internmeet_mobile/features/interview/data/datasources/interview_remote_data_source.dart';
import 'package:internmeet_mobile/features/interview/data/models/interview_model.dart';
import 'package:internmeet_mobile/features/interview/data/repositories/interview_repository_impl.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_result.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_type.dart';
import 'package:internmeet_mobile/features/notification/data/repositories/notification_writer_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fake_transactions.dart';
import '../../application/fake_application_repository.dart';
import '../fake_interview_repository.dart';

class _MockRemote extends Mock implements InterviewRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late FakeTransactions transactions;
  late InterviewRepositoryImpl repository;
  setUp(() {
    remote = _MockRemote();
    transactions = FakeTransactions();
    transactions.documents['applications/p1_u1'] = {'status': 'interview'};
    transactions.documents['interviews/p1_u1_1'] = {'status': 'scheduled'};
    repository = InterviewRepositoryImpl(remote, const NotificationWriterImpl(), transactions);
  });

  Failure? failureOf<T>(Result<T> result) => result.when(success: (_) => null, failure: (f) => f);
  final application = sampleApplication(ApplicationStatus.interview);

  test('planlama: mülakat ve öğrenciye bildirim birlikte yazılır (INT-R4)', () async {
    final result = await repository.schedule(application, sampleInterviewInfo(meetingLink: 'meet.google.com/abc'),
        interviewId: 'p1_u1_1', createdBy: 'owner1');
    expect(failureOf(result), isNull);
    expect(transactions.writes.keys, unorderedEquals(['interviews/p1_u1_1', 'notifications/auto']));
    expect(transactions.writes['interviews/p1_u1_1'], allOf(
      containsPair('status', 'scheduled'),
      containsPair('applicationId', 'p1_u1'),
      containsPair('postingId', 'p1'),
      containsPair('meetingLink', 'https://meet.google.com/abc'),
      containsPair('createdBy', 'owner1'),
    ));
    expect(transactions.writes['notifications/auto'], allOf(
      containsPair('userId', 'u1'),
      containsPair('type', 'interview'),
      containsPair('title', 'Mülakata davet edildiniz'),
      containsPair('relatedId', 'p1_u1_1'),
    ));
  });

  test('başvuru bu arada geri çekildiyse planlanmaz ve güncellenmez', () async {
    transactions.documents['applications/p1_u1'] = {'status': 'withdrawn'};
    final results = [
      await repository.schedule(application, sampleInterviewInfo(), interviewId: 'p1_u1_1', createdBy: 'owner1'),
      await repository.update(sampleInterview(), sampleInterviewInfo(), changedBy: 'owner1'),
    ];
    for (final result in results) {
      expect(failureOf(result)?.message, 'Başvuru artık mülakat aşamasında değil.');
    }
    expect(transactions.writes, isEmpty);
  });

  test('güncelleme: yüz yüze olunca link silinir, bildirim gider', () async {
    await repository.update(
        sampleInterview(), sampleInterviewInfo(type: InterviewType.onsite, location: 'Kızılay'),
        changedBy: 'owner1');
    final write = transactions.writes['interviews/p1_u1_1']!;
    expect(write, allOf(containsPair('meetingLink', null), containsPair('location', 'Kızılay')));
    // Kural güncellemede yalnızca bu alanlara izin verir.
    expect(write.keys, unorderedEquals(
        ['scheduledAt', 'durationMinutes', 'type', 'meetingLink', 'location', 'note', 'updatedAt']));
    expect(transactions.writes['notifications/auto'], containsPair('title', 'Mülakat bilgileri güncellendi'));
  });

  test('iptal: kayıt silinmez, bildirim gider (INT-R8); sonuçta bildirim gitmez', () async {
    await repository.cancel(sampleInterview(), changedBy: 'owner1');
    expect(transactions.writes['interviews/p1_u1_1']!.keys, unorderedEquals(['status', 'updatedAt']));
    expect(transactions.writes['interviews/p1_u1_1'], containsPair('status', 'cancelled'));
    expect(transactions.writes['notifications/auto'], containsPair('title', 'Mülakat iptal edildi'));

    transactions.writes.clear();
    await repository.recordResult(sampleInterview(), InterviewResult.negative, evaluation: ' ');
    expect(transactions.writes.keys, ['interviews/p1_u1_1']); // başvuruya da dokunulmaz (INT-R7)
    expect(transactions.writes['interviews/p1_u1_1'], allOf(
      containsPair('status', 'completed'),
      containsPair('result', 'negative'),
      containsPair('evaluation', null),
    ));
  });

  test('bu arada iptal edilmiş mülakatta işlem yapılmaz', () async {
    transactions.documents['interviews/p1_u1_1'] = {'status': 'cancelled'};
    expect(failureOf(await repository.recordResult(sampleInterview(), InterviewResult.positive)),
        isA<ValidationFailure>());
    expect(transactions.writes, isEmpty);
  });

  test('okuma: yazılan bilgi aynen geri gelir, en yeni mülakat üstte', () async {
    Map<String, dynamic> stored(int day) => {
          ...interviewToFirestore(
              application, sampleInterviewInfo(scheduledAt: DateTime(2027, 1, day, 10)), 'owner1'),
        };
    const filter = (applicationId: 'p1_u1', companyId: 'c1', studentId: null);
    when(() => remote.watchOfApplication(filter))
        .thenAnswer((_) => Stream.value([(id: 'a', data: stored(5)), (id: 'b', data: stored(9))]));
    final interviews = await repository.watchOfApplication(filter).first;
    expect(interviews.map((item) => item.id), ['b', 'a']);
    expect(interviews.last.info, sampleInterviewInfo(scheduledAt: DateTime(2027, 1, 5, 10)));
    expect(interviews.last.studentName, 'Ali Veli');

    when(() => remote.fetchById('yok'))
        .thenThrow(FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'));
    expect(failureOf(await repository.getById('yok')), isA<PermissionFailure>());
  });
}
