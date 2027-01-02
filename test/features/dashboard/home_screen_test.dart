import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/app.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/router/app_router.dart';
import 'package:internmeet_mobile/core/router/app_routes.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/core/widgets/stat_card.dart';
import 'package:internmeet_mobile/features/application/domain/entities/application_status.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/watch_company_applications_use_case.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/watch_my_applications_use_case.dart';
import 'package:internmeet_mobile/features/application/presentation/providers/application_providers.dart';
import 'package:internmeet_mobile/features/auth/domain/entities/app_user.dart';
import 'package:internmeet_mobile/features/auth/presentation/providers/current_user_provider.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_status.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/watch_companies_by_status_use_case.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/watch_my_company_use_case.dart';
import 'package:internmeet_mobile/features/company/presentation/providers/company_providers.dart';
import 'package:internmeet_mobile/features/dashboard/domain/usecases/get_latest_open_postings_use_case.dart';
import 'package:internmeet_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:internmeet_mobile/features/dashboard/presentation/widgets/admin_home_view.dart';
import 'package:internmeet_mobile/features/dashboard/presentation/widgets/career_center_home_view.dart';
import 'package:internmeet_mobile/features/dashboard/presentation/widgets/company_home_view.dart';
import 'package:internmeet_mobile/features/dashboard/presentation/widgets/student_home_view.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/watch_my_interviews_use_case.dart';
import 'package:internmeet_mobile/features/interview/presentation/providers/interview_providers.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_status.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/watch_company_postings_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/watch_saved_postings_use_case.dart';
import 'package:internmeet_mobile/features/posting/presentation/providers/posting_providers.dart';
import 'package:internmeet_mobile/features/report/domain/entities/system_count.dart';
import 'package:internmeet_mobile/features/report/domain/usecases/get_new_application_count_use_case.dart';
import 'package:internmeet_mobile/features/report/domain/usecases/get_system_count_use_case.dart';
import 'package:internmeet_mobile/features/report/presentation/providers/report_providers.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_cv.dart';
import 'package:internmeet_mobile/features/student_cv/domain/usecases/watch_my_cv_use_case.dart';
import 'package:internmeet_mobile/features/student_cv/presentation/providers/cv_providers.dart';

import '../application/fake_application_repository.dart';
import '../company/fake_company_repository.dart';
import '../interview/fake_interview_repository.dart';
import '../posting/fake_posting_repository.dart';
import '../report/fake_report_repository.dart';
import '../student_cv/fake_cv_repository.dart';

void main() {
  late FakePostingRepository postings;
  late FakeApplicationRepository applications;
  late FakeInterviewRepository interviews;
  late FakeCompanyRepository companies;
  late FakeReportRepository reports;
  late StudentCv cv;
  setUp(() {
    postings = FakePostingRepository([samplePosting()]);
    applications = FakeApplicationRepository();
    interviews = FakeInterviewRepository();
    companies = FakeCompanyRepository([sampleCompany(CompanyStatus.approved, activePostingCount: 1)]);
    reports = FakeReportRepository();
    cv = StudentCv(profile: completeProfile, items: [sampleEducation]);
  });

  Future<void> open(
    WidgetTester tester,
    AppRole role, {
    String? companyId = 'c1',
    Size size = const Size(400, 1800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: [
      sessionProvider.overrideWithValue(Session(role: role, userId: 'u1')),
      currentUserProvider.overrideWith((ref) => Stream.value(AppUser(
            uid: 'u1',
            email: 'u1@test.com',
            fullName: 'Ali Veli',
            role: role,
            isActive: true,
            companyId: role == AppRole.company ? companyId : null,
          ))),
      watchMyCvUseCaseProvider.overrideWithValue(WatchMyCvUseCase(FakeCvRepository(cv))),
      watchMyApplicationsUseCaseProvider.overrideWithValue(WatchMyApplicationsUseCase(applications)),
      watchCompanyApplicationsUseCaseProvider.overrideWithValue(WatchCompanyApplicationsUseCase(applications)),
      watchMyInterviewsUseCaseProvider.overrideWithValue(WatchMyInterviewsUseCase(interviews)),
      getLatestOpenPostingsUseCaseProvider.overrideWithValue(GetLatestOpenPostingsUseCase(postings)),
      watchCompanyPostingsUseCaseProvider.overrideWithValue(WatchCompanyPostingsUseCase(postings)),
      watchSavedPostingsUseCaseProvider.overrideWithValue(WatchSavedPostingsUseCase(FakeSavedPostingRepository())),
      watchMyCompanyUseCaseProvider.overrideWithValue(WatchMyCompanyUseCase(companies)),
      watchCompaniesByStatusUseCaseProvider.overrideWithValue(WatchCompaniesByStatusUseCase(companies)),
      getSystemCountUseCaseProvider.overrideWithValue(GetSystemCountUseCase(reports)),
      getNewApplicationCountUseCaseProvider.overrideWithValue(GetNewApplicationCountUseCase(reports)),
    ]);
    addTearDown(container.dispose);
    container.listen(currentUserProvider, (_, _) {}); // gerçek uygulamada oturum bunu hep dinler
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const App()));
    await tester.pumpAndSettle();
    container.read(appRouterProvider).go(AppRoutes.home);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Kartın gösterdiği sayı.
  Finder stat(String label, String value) =>
      find.descendant(of: find.widgetWithText(StatCard, label), matching: find.text(value));

  testWidgets('her rol kendi ana sayfasını görür (T-DASH-01, DASH-R1)', (tester) async {
    for (final (role, view) in [
      (AppRole.student, StudentHomeView),
      (AppRole.company, CompanyHomeView),
      (AppRole.careerCenter, CareerCenterHomeView),
      (AppRole.admin, AdminHomeView),
    ]) {
      await open(tester, role);
      expect(find.byType(view), findsOneWidget, reason: role.code);
      expect(find.text('Merhaba, Ali Veli'), findsOneWidget);
      await tester.pumpWidget(const SizedBox()); // sonraki rol için sıfırdan başla
    }
  });

  group('Öğrenci', () {
    testWidgets('özet, en yakın mülakat ve başvurmadığı ilanlar görünür', (tester) async {
      applications.applications.addAll([
        sampleApplication(ApplicationStatus.interview, id: 'a', postingId: 'p2'),
        sampleApplication(ApplicationStatus.rejected, id: 'b', postingId: 'p3'),
      ]);
      interviews.interviews.addAll([
        sampleInterview(id: 'eski', info: pastInterviewInfo()),
        sampleInterview(id: 'yeni', info: sampleInterviewInfo(note: 'Yaklaşan')),
      ]);
      postings.postings.addAll([
        samplePosting(id: 'p2', title: 'Başvurduğum ilan'),
        samplePosting(id: 'p4', title: 'Dolu ilan', acceptedCount: 3),
      ]);
      await open(tester, AppRole.student);
      expect(stat('Toplam', '2'), findsOneWidget);
      expect(stat('Bekleyen', '1'), findsOneWidget);
      expect(stat('Kabul', '0'), findsOneWidget);
      expect(stat('Red', '1'), findsOneWidget);
      expect(find.text('Yaklaşan'), findsOneWidget);
      expect(find.text('Kalan kontenjan: 3'), findsOneWidget); // yalnızca p1
      expect(find.text('Başvurduğum ilan'), findsNothing);
      expect(find.text('Dolu ilan'), findsNothing);
      expect(find.text('CV\'ni tamamla'), findsNothing); // başvuruya hazır
    });

    testWidgets('"Raporlarım" raporu açar, geri tuşu ana sayfaya döner', (tester) async {
      await open(tester, AppRole.student);
      await tap(tester, find.text('Raporlarım'));
      expect(find.text('Raporlar'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Merhaba, Ali Veli'), findsOneWidget);
    });

    testWidgets('boş durumlar', (tester) async {
      postings.postings.clear();
      cv = const StudentCv();
      await open(tester, AppRole.student);
      expect(find.text('Şu an yayında ilan bulunmuyor.'), findsOneWidget);
      expect(find.text('Planlanmış mülakatınız yok.'), findsOneWidget);
      expect(find.text('%0'), findsOneWidget);
      expect(find.text('CV\'ni tamamla'), findsOneWidget);
    });

    testWidgets('ilanlar yüklenemese de diğer kartlar görünür; tekrar denenir (T-DASH-03, DASH-R2)', (tester) async {
      postings.nextFailure = const NetworkFailure();
      await open(tester, AppRole.student);
      expect(find.text('İnternet bağlantısı yok.'), findsOneWidget);
      expect(find.text('CV doluluk oranı'), findsOneWidget);
      expect(stat('Toplam', '0'), findsOneWidget);
      postings.nextFailure = null;
      await tap(tester, find.text('Tekrar dene'));
      expect(find.text('Mobil Uygulama Stajyeri'), findsOneWidget);
    });
  });

  group('Şirket', () {
    FilledButton newPosting(WidgetTester tester) =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Yeni ilan'));

    testWidgets('onay bekliyorsa uyarı görünür, "Yeni ilan" pasiftir (T-DASH-02, DASH-R4)', (tester) async {
      companies.companies[0] = sampleCompany(CompanyStatus.pending);
      await open(tester, AppRole.company);
      expect(find.text('Onay bekleniyor'), findsOneWidget);
      expect(newPosting(tester).onPressed, isNull);
    });

    testWidgets('reddedildiyse gerekçe ve yeniden gönderme butonu görünür', (tester) async {
      companies.companies[0] = sampleCompany(CompanyStatus.rejected);
      await open(tester, AppRole.company);
      expect(find.textContaining('Vergi numarası hatalı.'), findsOneWidget);
      expect(find.text('Düzenleyip tekrar gönder'), findsOneWidget);
      expect(newPosting(tester).onPressed, isNull);
    });

    testWidgets('onaylıysa sayılar ve en çok başvuru alan ilanlar görünür', (tester) async {
      postings.postings
        ..clear()
        ..addAll([
          samplePosting(id: 'az', title: 'Az başvurulan', applicationCount: 1),
          samplePosting(id: 'cok', title: 'Çok başvurulan', applicationCount: 7, acceptedCount: 1),
          samplePosting(id: 'taslak', title: 'Taslak ilan', status: PostingStatus.draft),
        ]);
      await open(tester, AppRole.company);
      expect(find.text('Onay bekleniyor'), findsNothing);
      expect(newPosting(tester).onPressed, isNotNull);
      expect(stat('Aktif ilan', '1'), findsOneWidget);
      expect(stat('Yeni başvuru', '4'), findsOneWidget);
      expect(find.text('7 başvuru · 1 kabul'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Çok başvurulan')).dy,
          lessThan(tester.getTopLeft(find.text('Az başvurulan')).dy));
      expect(find.text('Taslak ilan'), findsNothing);
      await tap(tester, find.text('Çok başvurulan'));
      expect(find.text('Gelen Başvurular'), findsOneWidget);
    });

    testWidgets('şirket bilgisi girilmemişse profile yönlendirir', (tester) async {
      await open(tester, AppRole.company, companyId: null);
      await tap(tester, find.text('Şirket profiline git'));
      expect(find.text('Şirket Profili'), findsOneWidget);
    });
  });

  testWidgets('kariyer merkezi: onay bekleyenler ve genel sayılar', (tester) async {
    await open(tester, AppRole.careerCenter);
    expect(stat('Öğrenci', '40'), findsOneWidget);
    expect(stat('Yayındaki ilan', '9'), findsOneWidget);
    await tap(tester, find.widgetWithText(StatCard, 'Onay bekleyen şirket'));
    expect(find.text('Şirket Onayları'), findsOneWidget);
  });

  // Alt menüde olmayan sayfalar ana sayfanın üstüne açılır; geri tuşu uygulamadan çıkarmaz.
  for (final label in ['Tüm başvurular', 'Roller ve yetkiler', 'İşlem kayıtları']) {
    testWidgets('admin: "$label" sayfasından geri tuşu ana sayfaya döner', (tester) async {
      await open(tester, AppRole.admin);
      await tap(tester, find.text(label));
      expect(find.byType(AdminHomeView), findsNothing);
      expect(find.byType(BackButton), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AdminHomeView), findsOneWidget);
    });
  }

  testWidgets('admin: bir sayı okunamazsa diğerleri görünür; aşağı çekince yenilenir (DASH-R2, DASH-R3)',
      (tester) async {
    reports.failing.add(SystemCount.applications);
    await open(tester, AppRole.admin);
    expect(stat('Kullanıcı', '48'), findsOneWidget);
    expect(stat('Başvuru', 'Yüklenemedi, tekrar dene'), findsOneWidget);
    expect(find.text('Kullanıcı yönetimi'), findsOneWidget);
    reports.failing.clear();
    reports.counts[SystemCount.users] = 49;
    await tester.fling(find.text('Merhaba, Ali Veli'), const Offset(0, 500), 1000);
    await tester.pumpAndSettle();
    expect(stat('Kullanıcı', '49'), findsOneWidget);
    expect(stat('Başvuru', '31'), findsOneWidget);
  });

  for (final role in [AppRole.student, AppRole.company, AppRole.careerCenter, AppRole.admin]) {
    testWidgets('küçük ekran ve büyük yazıda taşma olmaz: ${role.code} (NFR-04)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      interviews.interviews.add(sampleInterview());
      reports.failing.add(SystemCount.companies);
      companies.companies[0] = sampleCompany(CompanyStatus.rejected);
      await open(tester, role, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
    });
  }
}
