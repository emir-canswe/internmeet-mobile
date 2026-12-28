import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/app.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/router/app_router.dart';
import 'package:internmeet_mobile/core/router/app_routes.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/core/widgets/app_date_field.dart';
import 'package:internmeet_mobile/core/widgets/app_time_field.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_status.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/change_application_status_use_case.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/watch_application_detail_use_case.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/watch_my_applications_use_case.dart';
import 'package:internmeet_mobile/features/application/presentation/providers/application_providers.dart';
import 'package:internmeet_mobile/features/auth/domain/entities/app_user.dart';
import 'package:internmeet_mobile/features/auth/presentation/providers/current_user_provider.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_result.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_status.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_type.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/cancel_interview_use_case.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/get_interview_use_case.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/record_interview_result_use_case.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/schedule_interview_use_case.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/update_interview_use_case.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/watch_application_interviews_use_case.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/watch_my_interviews_use_case.dart';
import 'package:internmeet_mobile/features/interview/presentation/providers/interview_providers.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/get_posting_by_id_use_case.dart';
import 'package:internmeet_mobile/features/posting/presentation/providers/posting_providers.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_cv.dart';
import 'package:internmeet_mobile/features/student_cv/domain/usecases/get_student_cv_use_case.dart';
import 'package:internmeet_mobile/features/student_cv/presentation/providers/cv_providers.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_cities_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_universities_use_case.dart';
import 'package:internmeet_mobile/features/system_data/presentation/providers/lookup_providers.dart';

import '../../application/fake_application_repository.dart';
import '../../posting/fake_posting_repository.dart';
import '../../student_cv/fake_cv_repository.dart';
import '../../system_data/fake_lookup_repository.dart';
import '../fake_interview_repository.dart';

void main() {
  late FakeApplicationRepository applications;
  late FakeInterviewRepository repository;
  setUp(() {
    applications = FakeApplicationRepository([sampleApplication(ApplicationStatus.interview)]);
    repository = FakeInterviewRepository();
  });

  Future<void> open(
    WidgetTester tester,
    String location, {
    AppRole role = AppRole.student,
    Size size = const Size(400, 1400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final lookups = FakeLookupRepository.seed();
    final container = ProviderContainer(overrides: [
      sessionProvider.overrideWithValue(Session(role: role, userId: 'u1')),
      currentUserProvider.overrideWith((ref) => Stream.value(AppUser(
            uid: 'u1',
            email: 'u1@test.com',
            fullName: 'Ali Veli',
            role: role,
            isActive: true,
            companyId: role == AppRole.company ? 'c1' : null,
          ))),
      getCitiesUseCaseProvider.overrideWithValue(GetCitiesUseCase(lookups)),
      getUniversitiesUseCaseProvider.overrideWithValue(GetUniversitiesUseCase(lookups)),
      getStudentCvUseCaseProvider.overrideWithValue(GetStudentCvUseCase(
          FakeCvRepository(StudentCv(profile: completeProfile, items: [sampleEducation])))),
      getPostingByIdUseCaseProvider
          .overrideWithValue(GetPostingByIdUseCase(FakePostingRepository([samplePosting()]))),
      changeApplicationStatusUseCaseProvider.overrideWithValue(ChangeApplicationStatusUseCase(applications)),
      watchMyApplicationsUseCaseProvider.overrideWithValue(WatchMyApplicationsUseCase(applications)),
      watchApplicationDetailUseCaseProvider.overrideWithValue(WatchApplicationDetailUseCase(applications)),
      watchMyInterviewsUseCaseProvider.overrideWithValue(WatchMyInterviewsUseCase(repository)),
      watchApplicationInterviewsUseCaseProvider.overrideWithValue(WatchApplicationInterviewsUseCase(repository)),
      getInterviewUseCaseProvider.overrideWithValue(GetInterviewUseCase(repository)),
      scheduleInterviewUseCaseProvider.overrideWithValue(ScheduleInterviewUseCase(repository)),
      updateInterviewUseCaseProvider.overrideWithValue(UpdateInterviewUseCase(repository)),
      cancelInterviewUseCaseProvider.overrideWithValue(CancelInterviewUseCase(repository)),
      recordInterviewResultUseCaseProvider.overrideWithValue(RecordInterviewResultUseCase(repository)),
    ]);
    addTearDown(container.dispose);
    container.listen(currentUserProvider, (_, _) {}); // gerçek uygulamada oturum bunu hep dinler
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const App()));
    await tester.pumpAndSettle();
    container.read(appRouterProvider).go(location);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final applicant = AppRoutes.applicantDetailOf('p1_u1');

  /// Tarihte sonraki ay seçilir; böylece test hangi gün çalışırsa çalışsın tarih gelecektedir.
  Future<void> pickDateAndTime(WidgetTester tester) async {
    await tap(tester, find.byType(AppDateField));
    await tap(tester, find.byTooltip('Sonraki ay'));
    await tap(tester, find.text('15'));
    await tap(tester, find.text('Tamam'));
    await tap(tester, find.byType(AppTimeField));
    expect(find.text('AM'), findsNothing); // 24 saat
    await tap(tester, find.text('Tamam')); // 10:00
  }

  testWidgets('S19 → "Mülakata çağır" durumu değiştirir ve S20\'yi açar; mülakat planlanır (FR-INT-01)', (tester) async {
    applications.applications[0] = sampleApplication(ApplicationStatus.reviewing);
    await open(tester, applicant, role: AppRole.company);
    expect(find.text('Mülakat planla'), findsNothing);
    await tap(tester, find.text('Mülakata çağır'));
    expect(applications.applications.single.status, ApplicationStatus.interview);
    expect(find.text('Mülakat Planla'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // önceki sayfanın mesajı kapansın, butonun önünde durmasın
    await tester.pumpAndSettle();

    await tap(tester, find.text('Mülakatı planla'));
    expect(find.text('Mülakat tarihini seçin.'), findsOneWidget);
    expect(find.text('Mülakat saatini seçin.'), findsOneWidget);
    expect(find.text('Toplantı linkini girin.'), findsOneWidget);
    expect(repository.interviews, isEmpty);

    await pickDateAndTime(tester);
    expect(find.text('10:00'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Toplantı linki'), 'meet.google.com/abc');
    await tap(tester, find.text('Mülakatı planla'));
    expect(find.text('Mülakat planlandı.'), findsOneWidget);
    final info = repository.interviews.single.info;
    expect((info.scheduledAt.day, info.scheduledAt.hour, info.durationMinutes), (15, 10, 30));
    // Aday Detayı'na dönülür; planlanmış mülakat varken yenisi planlanamaz (INT-R5).
    expect(find.text('Planlandı'), findsOneWidget);
    expect(find.text('Mülakat planla'), findsNothing);
  });

  testWidgets('S20: yüz yüze seçilince adres istenir', (tester) async {
    await open(tester, AppRoutes.interviewNewOf('p1_u1'), role: AppRole.company);
    await tap(tester, find.text('Online'));
    await tap(tester, find.text('Yüz yüze').last);
    expect(find.text('Toplantı linki'), findsNothing);
    await pickDateAndTime(tester);
    await tap(tester, find.text('Mülakatı planla'));
    expect(find.text('Mülakat adresini girin.'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Adres'), 'Kızılay, Ankara');
    await tap(tester, find.text('Mülakatı planla'));
    expect(repository.interviews.single.info.type, InterviewType.onsite);
  });

  testWidgets('S20: başvuru mülakat aşamasında değilse form açılmaz (INT-R1)', (tester) async {
    applications.applications[0] = sampleApplication(ApplicationStatus.pending);
    await open(tester, AppRoutes.interviewNewOf('p1_u1'), role: AppRole.company);
    expect(find.text('Bu başvuru mülakat aşamasında değil.'), findsOneWidget);
  });

  testWidgets('S20: düzenlenir, onayla iptal edilir; saati gelmeden sonuç girilemez (FR-INT-02)', (tester) async {
    repository.interviews.add(sampleInterview());
    await open(tester, applicant, role: AppRole.company);
    await tap(tester, find.text('Mülakatı düzenle'));
    expect(find.text('Sonuç gir'), findsNothing);
    await tester.enterText(find.widgetWithText(TextFormField, 'Not (isteğe bağlı)'), 'Kimlik getirin.');
    await tap(tester, find.text('Değişiklikleri kaydet'));
    expect(repository.interviews.single.info.note, 'Kimlik getirin.');
    expect(find.text('Kimlik getirin.'), findsOneWidget);

    await tap(tester, find.text('Mülakatı düzenle'));
    await tap(tester, find.text('İptal et'));
    await tap(tester, find.widgetWithText(FilledButton, 'İptal et'));
    expect(repository.interviews.single.status, InterviewStatus.cancelled);
    expect(find.text('İptal Edildi'), findsOneWidget);
    expect(find.text('Mülakat planla'), findsOneWidget); // yenisi planlanabilir
  });

  testWidgets('S20: saati geçince sonuç girilir, başvurunun durumu değişmez (FR-INT-04, INT-R7)', (tester) async {
    repository.interviews.add(sampleInterview(info: pastInterviewInfo()));
    await open(tester, applicant, role: AppRole.company);
    await tap(tester, find.text('Sonuç gir veya düzenle'));
    await tap(tester, find.text('Sonuç gir'));
    await tap(tester, find.text('Sonucu kaydet'));
    expect(find.text('Sonucu seçin.'), findsOneWidget);
    await tap(tester, find.byType(DropdownButtonFormField<InterviewResult>));
    await tap(tester, find.text('Olumlu').last);
    await tester.enterText(find.widgetWithText(TextFormField, 'Değerlendirme (isteğe bağlı)'), 'İletişimi güçlü.');
    await tap(tester, find.text('Sonucu kaydet'));
    expect(repository.interviews.single.result, InterviewResult.positive);
    expect(find.text('Sonuç: Olumlu'), findsOneWidget);
    expect(find.text('İletişimi güçlü.'), findsOneWidget);
    expect(applications.applications.single.status, ApplicationStatus.interview);
  });

  group('S14 Mülakatlarım', () {
    testWidgets('boşken açıklama görünür (T-INT-05)', (tester) async {
      await open(tester, AppRoutes.myApplications);
      await tap(tester, find.byTooltip('Mülakatlarım'));
      expect(find.text('Planlanmış mülakatınız yok.'), findsOneWidget);
    });

    testWidgets('yaklaşan ve geçmiş ayrılır; link kopyalanır; sonuç gösterilmez (FR-INT-03)', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
        return null;
      });
      addTearDown(() =>
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      repository.interviews.addAll([
        sampleInterview(
            id: 'a',
            info: pastInterviewInfo(),
            status: InterviewStatus.completed,
            result: InterviewResult.negative,
            evaluation: 'Şirket içi not'),
        sampleInterview(id: 'b'),
      ]);
      await open(tester, AppRoutes.myInterviews);
      expect(find.text('Planlandı'), findsOneWidget);
      expect(find.text('Tamamlandı'), findsNothing);
      await tap(tester, find.text('https://meet.google.com/abc'));
      expect(copied, 'https://meet.google.com/abc');
      expect(find.text('Link kopyalandı.'), findsOneWidget);
      await tap(tester, find.text('Geçmiş'));
      expect(find.text('Tamamlandı'), findsOneWidget);
      expect(find.textContaining('Olumsuz'), findsNothing);
      expect(find.text('Şirket içi not'), findsNothing);
    });
  });

  testWidgets('S12: öğrenci mülakatı görür, düzenleyemez', (tester) async {
    repository.interviews.add(sampleInterview());
    await open(tester, AppRoutes.applicationDetailOf('p1_u1'));
    expect(find.text('30 dakika · Online'), findsOneWidget);
    expect(find.text('Mülakatı düzenle'), findsNothing);
  });

  for (final (location, role) in [
    (AppRoutes.myInterviews, AppRole.student),
    (AppRoutes.applicationDetailOf('p1_u1'), AppRole.student),
    (AppRoutes.interviewNewOf('p1_u1'), AppRole.company),
    (AppRoutes.interviewEditOf('p1_u1_1'), AppRole.company),
    (AppRoutes.applicantDetailOf('p1_u1'), AppRole.company),
  ]) {
    testWidgets('küçük ekran ve büyük yazıda taşma olmaz: $location (NFR-04)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      repository.interviews.add(sampleInterview(info: pastInterviewInfo()));
      await open(tester, location, role: role, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
    });
  }
}
