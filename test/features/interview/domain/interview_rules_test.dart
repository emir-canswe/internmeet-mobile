import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_status.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_info.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_result.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_status.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_type.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/cancel_interview_use_case.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/record_interview_result_use_case.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/schedule_interview_use_case.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/update_interview_use_case.dart';

import '../../application/fake_application_repository.dart';
import '../fake_interview_repository.dart';

void main() {
  late FakeInterviewRepository repository;
  setUp(() => repository = FakeInterviewRepository());

  String? messageOf<T>(Result<T> result) => result.when(success: (_) => null, failure: (f) => f.message);

  Future<String?> schedule({ApplicationStatus status = ApplicationStatus.interview, InterviewInfo? info}) async =>
      messageOf(await ScheduleInterviewUseCase(repository)(ScheduleInterviewParams(
          application: sampleApplication(status), info: info ?? sampleInterviewInfo(), createdBy: 'owner1')));

  group('Planlama', () {
    test('yalnızca mülakat aşamasındaki başvuruya (T-INT-01, INT-R1)', () async {
      for (final status in ApplicationStatus.values) {
        repository.interviews.clear();
        expect(await schedule(status: status), status == ApplicationStatus.interview ? isNull : isNotNull,
            reason: '$status');
      }
    });

    test('türe göre link ya da adres zorunlu (T-INT-02, INT-R3)', () async {
      expect(await schedule(info: sampleInterviewInfo(meetingLink: ' ')), 'Toplantı linkini girin.');
      expect(await schedule(info: sampleInterviewInfo(meetingLink: 'link yok')), 'Geçerli bir bağlantı girin.');
      expect(await schedule(info: sampleInterviewInfo(type: InterviewType.onsite)), 'Mülakat adresini girin.');
      expect(repository.interviews, isEmpty);
      expect(
          await schedule(
              info: sampleInterviewInfo(type: InterviewType.onsite, meetingLink: null, location: 'Kızılay')),
          isNull);
    });

    test('zaman gelecekte, süre 15-180 dakika (T-INT-03, INT-R2)', () async {
      expect(await schedule(info: pastInterviewInfo()), 'Mülakat zamanı gelecekte olmalıdır.');
      for (final (minutes, isValid) in [(14, false), (15, true), (180, true), (181, false)]) {
        repository.interviews.clear();
        expect(await schedule(info: sampleInterviewInfo(durationMinutes: minutes)), isValid ? isNull : isNotNull,
            reason: '$minutes');
      }
    });

    test('aynı anda tek planlanmış mülakat; iptalden sonra yenisi planlanır (INT-R5)', () async {
      expect(await schedule(), isNull);
      expect(await schedule(), 'Bu başvurunun zaten planlanmış bir mülakatı var.');
      await repository.cancel(repository.interviews.single, changedBy: 'owner1');
      expect(await schedule(), isNull);
      expect(repository.interviews.map((item) => item.id), ['p1_u1_1', 'p1_u1_2']);
    });
  });

  group('Sonuç, güncelleme ve iptal', () {
    Future<String?> record(Interview interview) async {
      repository.interviews
        ..clear()
        ..add(interview);
      return messageOf(await RecordInterviewResultUseCase(repository)(
          RecordInterviewResultParams(interview: interview, result: InterviewResult.positive)));
    }

    test('gelecekteki mülakata sonuç girilemez (T-INT-04, INT-R6)', () async {
      expect(await record(sampleInterview()), 'Sonuç ancak mülakat saatinden sonra girilebilir.');
      expect(await record(sampleInterview(info: pastInterviewInfo())), isNull);
      expect(repository.interviews.single.status, InterviewStatus.completed);
    });

    test('sonuçlanmış ya da iptal edilmiş mülakat değiştirilemez', () async {
      for (final status in [InterviewStatus.completed, InterviewStatus.cancelled]) {
        final interview = sampleInterview(info: pastInterviewInfo(), status: status);
        expect(await record(interview), isNotNull);
        expect(
            messageOf(await CancelInterviewUseCase(repository)(
                CancelInterviewParams(interview: interview, changedBy: 'owner1'))),
            isNotNull);
        expect(
            await UpdateInterviewUseCase(repository)(UpdateInterviewParams(
                interview: interview, info: sampleInterviewInfo(), changedBy: 'owner1')),
            isA<Error<void>>().having((e) => e.failure, 'failure', isA<ValidationFailure>()));
        expect(repository.interviews.single, interview);
      }
    });
  });

  test('görüşme sürerken mülakat hâlâ yaklaşan sayılır', () {
    final now = DateTime.now();
    Interview at(Duration ago) =>
        sampleInterview(info: sampleInterviewInfo(scheduledAt: now.subtract(ago), durationMinutes: 30));
    expect(at(const Duration(minutes: 10)).isUpcoming, isTrue);
    expect(at(const Duration(minutes: 31)).isUpcoming, isFalse);
    expect(sampleInterview(status: InterviewStatus.cancelled).isUpcoming, isFalse);
  });
}
