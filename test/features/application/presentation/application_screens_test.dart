import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/app.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/router/app_router.dart';
import 'package:internmeet_mobile/core/router/app_routes.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_status.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/apply_to_posting_use_case.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/change_application_status_use_case.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/watch_all_applications_use_case.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/watch_application_detail_use_case.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/watch_company_applications_use_case.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/watch_my_applications_use_case.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/withdraw_application_use_case.dart';
import 'package:internmeet_mobile/features/application/presentation/providers/application_providers.dart';
import 'package:internmeet_mobile/features/auth/domain/entities/app_user.dart';
import 'package:internmeet_mobile/features/auth/presentation/providers/current_user_provider.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/watch_application_interviews_use_case.dart';
import 'package:internmeet_mobile/features/interview/presentation/providers/interview_providers.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/get_posting_by_id_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/get_published_postings_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/watch_company_postings_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/watch_saved_postings_use_case.dart';
import 'package:internmeet_mobile/features/posting/presentation/providers/posting_providers.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_cv.dart';
import 'package:internmeet_mobile/features/student_cv/domain/usecases/get_student_cv_use_case.dart';
import 'package:internmeet_mobile/features/student_cv/domain/usecases/watch_my_cv_use_case.dart';
import 'package:internmeet_mobile/features/student_cv/presentation/providers/cv_providers.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_cities_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_universities_use_case.dart';
import 'package:internmeet_mobile/features/system_data/presentation/providers/lookup_providers.dart';

import '../../interview/fake_interview_repository.dart';
import '../../posting/fake_posting_repository.dart';
import '../../student_cv/fake_cv_repository.dart';
import '../../system_data/fake_lookup_repository.dart';
import '../fake_application_repository.dart';

void main() {
  late FakeApplicationRepository repository;
  late FakePostingRepository postings;
  setUp(() {
    repository = FakeApplicationRepository();
    postings = FakePostingRepository([samplePosting()]);
  });

  Future<void> open(
    WidgetTester tester,
    String location, {
    AppRole role = AppRole.student,
    Size size = const Size(400, 1000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final lookups = FakeLookupRepository.seed();
    final cvs = FakeCvRepository(StudentCv(profile: completeProfile, items: [sampleEducation]));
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
      watchMyCvUseCaseProvider.overrideWithValue(WatchMyCvUseCase(cvs)),
      getStudentCvUseCaseProvider.overrideWithValue(GetStudentCvUseCase(cvs)),
      getPublishedPostingsUseCaseProvider.overrideWithValue(GetPublishedPostingsUseCase(postings)),
      getPostingByIdUseCaseProvider.overrideWithValue(GetPostingByIdUseCase(postings)),
      watchCompanyPostingsUseCaseProvider.overrideWithValue(WatchCompanyPostingsUseCase(postings)),
      watchSavedPostingsUseCaseProvider.overrideWithValue(WatchSavedPostingsUseCase(FakeSavedPostingRepository())),
      applyToPostingUseCaseProvider.overrideWithValue(ApplyToPostingUseCase(repository)),
      withdrawApplicationUseCaseProvider.overrideWithValue(WithdrawApplicationUseCase(repository)),
      changeApplicationStatusUseCaseProvider.overrideWithValue(ChangeApplicationStatusUseCase(repository)),
      watchMyApplicationsUseCaseProvider.overrideWithValue(WatchMyApplicationsUseCase(repository)),
      watchAllApplicationsUseCaseProvider.overrideWithValue(WatchAllApplicationsUseCase(repository)),
      watchCompanyApplicationsUseCaseProvider.overrideWithValue(WatchCompanyApplicationsUseCase(repository)),
      watchApplicationInterviewsUseCaseProvider
          .overrideWithValue(WatchApplicationInterviewsUseCase(FakeInterviewRepository())),
      watchApplicationDetailUseCaseProvider.overrideWithValue(WatchApplicationDetailUseCase(repository)),
    ]);
    addTearDown(container.dispose);
    container.listen(currentUserProvider, (_, _) {}); // gerçek uygulamada oturum bunu hep dinler
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const App()));
    await tester.pumpAndSettle();
    container.read(appRouterProvider).go(location);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('Başvurma (S07)', () {
    testWidgets('ön yazıyla başvurulur, buton "Başvuruldu" olur (FR-APP-01)', (tester) async {
      await open(tester, AppRoutes.postingDetailOf('p1'));
      await tap(tester, find.text('Başvur'));
      await tester.enterText(find.byType(TextFormField), 'Çok istiyorum.');
      await tap(tester, find.text('Başvuruyu gönder'));
      expect(repository.lastDraft?.coverLetter, 'Çok istiyorum.');
      expect(repository.lastDraft?.universityName, isNotEmpty);
      expect(find.text('Başvurunuz gönderildi.'), findsOneWidget);
      final button = find.widgetWithText(FilledButton, 'Başvuruldu – Beklemede');
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
    });

    testWidgets('hata sayfanın içinde görünür, yazılan kalır', (tester) async {
      await open(tester, AppRoutes.postingDetailOf('p1'));
      await tap(tester, find.text('Başvur'));
      await tester.enterText(find.byType(TextFormField), 'Çok istiyorum.');
      repository.nextFailure = const NetworkFailure();
      await tap(tester, find.text('Başvuruyu gönder'));
      expect(find.text('İnternet bağlantısı yok.'), findsOneWidget);
      expect(find.text('Çok istiyorum.'), findsOneWidget);
    });
  });

  group('S11 Başvurularım', () {
    testWidgets('boşken "İlanlara göz at" (T-APP-07)', (tester) async {
      await open(tester, AppRoutes.myApplications);
      expect(find.text('Henüz başvurunuz yok.'), findsOneWidget);
      await tap(tester, find.text('İlanlara göz at'));
      expect(find.text('Mobil Uygulama Stajyeri'), findsOneWidget);
    });

    testWidgets('sekmeler devam eden ve sonuçlananları ayırır (APP-R2)', (tester) async {
      repository.applications.addAll([
        sampleApplication(ApplicationStatus.interview, id: 'a'),
        sampleApplication(ApplicationStatus.rejected, id: 'b'),
      ]);
      await open(tester, AppRoutes.myApplications);
      expect(find.text('Mülakat'), findsOneWidget);
      expect(find.text('Reddedildi'), findsOneWidget);
      await tap(tester, find.text('Devam Eden'));
      expect(find.text('Mülakat'), findsOneWidget);
      expect(find.text('Reddedildi'), findsNothing);
      await tap(tester, find.text('Sonuçlanan'));
      expect(find.text('Mülakat'), findsNothing);
      expect(find.text('Reddedildi'), findsOneWidget);
    });
  });

  testWidgets('S12: geçmiş görünür, başvuru onayla geri çekilir (FR-APP-04, FR-APP-09)', (tester) async {
    repository.applications.add(sampleApplication(ApplicationStatus.pending));
    await open(tester, AppRoutes.applicationDetailOf('p1_u1'));
    expect(find.text('Başvuru yapıldı'), findsOneWidget);
    expect(find.text('20.12.2026 14:30 · Öğrenci'), findsOneWidget);
    await tap(tester, find.text('Başvuruyu geri çek'));
    await tap(tester, find.text('Vazgeç'));
    expect(repository.applications.single.status, ApplicationStatus.pending);
    await tap(tester, find.text('Başvuruyu geri çek'));
    await tap(tester, find.text('Geri çek'));
    expect(repository.applications.single.status, ApplicationStatus.withdrawn);
    expect(find.text('Başvurunuz geri çekildi.'), findsOneWidget);
    expect(find.text('Başvuruyu geri çek'), findsNothing);
  });

  group('S18 Gelen Başvurular', () {
    setUp(() {
      postings.postings.add(samplePosting(id: 'p2', title: 'Veri Stajyeri'));
      repository.applications.addAll([
        sampleApplication(ApplicationStatus.pending, id: 'p1_a', studentName: 'Ali Veli'),
        sampleApplication(ApplicationStatus.reviewing, id: 'p2_b', postingId: 'p2', studentName: 'Ece Su'),
      ]);
    });

    testWidgets('duruma ve ilana göre filtrelenir (FR-APP-05)', (tester) async {
      await open(tester, AppRoutes.companyApplications, role: AppRole.company);
      expect(find.text('Ali Veli'), findsOneWidget);
      expect(find.text('Ece Su'), findsOneWidget);
      await tap(tester, find.widgetWithText(ChoiceChip, 'İnceleniyor'));
      expect(find.text('Ali Veli'), findsNothing);
      await tap(tester, find.text('Tüm ilanlar'));
      await tap(tester, find.text('Mobil Uygulama Stajyeri').last);
      expect(find.text('Bu filtreye uygun başvuru yok.'), findsOneWidget);
      await tap(tester, find.widgetWithText(ChoiceChip, 'Tümü'));
      expect(find.text('Ali Veli'), findsOneWidget);
      expect(find.text('Ece Su'), findsNothing);
    });

    testWidgets('ilandan gelince o ilan seçili açılır', (tester) async {
      await open(tester, AppRoutes.companyApplicationsOf('p2'), role: AppRole.company);
      expect(find.text('Veri Stajyeri'), findsOneWidget);
      expect(find.text('Ece Su'), findsOneWidget);
      expect(find.text('Ali Veli'), findsNothing);
    });
  });

  group('S29–S30 Tüm Başvurular', () {
    for (final role in [AppRole.careerCenter, AppRole.admin]) {
      testWidgets('${role.name}: başvuruları görür, süzer, inceler ama değiştiremez (FR-CAR-03)', (tester) async {
        repository.applications.addAll([
          sampleApplication(ApplicationStatus.pending, id: 'p1_a', studentName: 'Ali Veli'),
          sampleApplication(ApplicationStatus.reviewing, id: 'p2_b', postingId: 'p2', studentName: 'Ece Su'),
        ]);
        await open(tester, AppRoutes.allApplications, role: role, size: const Size(400, 1600));
        expect(find.text('Test Yazılım A.Ş.'), findsNWidgets(2)); // kartta şirket de yazar
        await tap(tester, find.widgetWithText(ChoiceChip, 'İnceleniyor'));
        expect(find.text('Ali Veli'), findsNothing);

        await tap(tester, find.text('Ece Su'));
        expect(find.text('Başvuru Detayı'), findsOneWidget);
        expect(find.text('ODTÜ'), findsOneWidget); // öğrencinin CV'si
        expect(find.text('Flutter öğreniyorum.'), findsOneWidget);
        expect(find.text('İlanı gör'), findsOneWidget);
        for (final action in ['İncelemeye al', 'Mülakata çağır', 'Kabul et', 'Reddet']) {
          expect(find.text(action), findsNothing);
        }
      });
    }

    testWidgets('öğrenci ve şirket açamaz', (tester) async {
      await open(tester, AppRoutes.allApplications);
      expect(find.text('Tüm Başvurular'), findsNothing);
    });
  });

  group('S19 Aday Detayı', () {
    Future<void> openApplicant(WidgetTester tester, ApplicationStatus status) {
      repository.applications.add(sampleApplication(status));
      return open(tester, AppRoutes.applicantDetailOf('p1_u1'), role: AppRole.company, size: const Size(400, 1600));
    }

    testWidgets('CV görünür; beklemedeyken yalnızca İncelemeye al ve Reddet (T-APP-08)', (tester) async {
      await openApplicant(tester, ApplicationStatus.pending);
      expect(find.text('ODTÜ'), findsOneWidget); // CV'deki okul
      expect(find.text('Flutter öğreniyorum.'), findsOneWidget);
      expect(find.text('Reddet'), findsOneWidget);
      expect(find.text('Kabul et'), findsNothing);
      expect(find.text('Mülakata çağır'), findsNothing);
      await tap(tester, find.text('İncelemeye al'));
      expect(repository.applications.single.status, ApplicationStatus.reviewing);
      expect(find.text('Mülakata çağır'), findsOneWidget);
    });

    testWidgets('kabul onay ister; sonrasında buton kalmaz (APP-R1)', (tester) async {
      await openApplicant(tester, ApplicationStatus.reviewing);
      await tap(tester, find.text('Kabul et'));
      expect(repository.applications.single.status, ApplicationStatus.reviewing);
      await tap(tester, find.widgetWithText(FilledButton, 'Kabul et'));
      expect(repository.applications.single.status, ApplicationStatus.accepted);
      expect(find.text('Başvuru kabul edildi.'), findsOneWidget);
      expect(find.text('Reddet'), findsNothing);
    });

    testWidgets('kontenjan doluysa Kabul et pasif', (tester) async {
      postings.postings[0] = samplePosting(acceptedCount: 3);
      await openApplicant(tester, ApplicationStatus.reviewing);
      expect(find.text('Kontenjan dolu'), findsOneWidget);
      expect(tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Kabul et')).onPressed, isNull);
    });

    testWidgets('red gerekçesi zorunlu, geçmişte görünür', (tester) async {
      await openApplicant(tester, ApplicationStatus.pending);
      await tap(tester, find.text('Reddet'));
      await tap(tester, find.widgetWithText(FilledButton, 'Reddet'));
      expect(find.text('Reddetme gerekçesi girin.'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Deneyim yetersiz.');
      await tap(tester, find.widgetWithText(FilledButton, 'Reddet'));
      expect(repository.applications.single.status, ApplicationStatus.rejected);
      expect(find.text('Deneyim yetersiz.'), findsOneWidget);
    });
  });

  for (final (location, role) in [
    (AppRoutes.myApplications, AppRole.student),
    (AppRoutes.applicationDetailOf('p1_u1'), AppRole.student),
    (AppRoutes.companyApplications, AppRole.company),
    (AppRoutes.applicantDetailOf('p1_u1'), AppRole.company),
    (AppRoutes.allApplications, AppRole.careerCenter),
    (AppRoutes.staffApplicationDetailOf('p1_u1'), AppRole.careerCenter),
  ]) {
    testWidgets('küçük ekran ve büyük yazıda taşma olmaz: $location (NFR-04)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      repository.applications.add(sampleApplication(ApplicationStatus.reviewing));
      await open(tester, location, role: role, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
    });
  }
}
