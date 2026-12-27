import 'package:fl_chart/fl_chart.dart';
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
import 'package:internmeet_mobile/features/application/domain/usecases/watch_my_applications_use_case.dart';
import 'package:internmeet_mobile/features/application/presentation/providers/application_providers.dart';
import 'package:internmeet_mobile/features/auth/domain/entities/app_user.dart';
import 'package:internmeet_mobile/features/auth/presentation/providers/current_user_provider.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_status.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/watch_my_company_use_case.dart';
import 'package:internmeet_mobile/features/company/presentation/providers/company_providers.dart';
import 'package:internmeet_mobile/features/interview/domain/entities/interview_status.dart';
import 'package:internmeet_mobile/features/interview/domain/usecases/watch_my_interviews_use_case.dart';
import 'package:internmeet_mobile/features/interview/presentation/providers/interview_providers.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/watch_company_postings_use_case.dart';
import 'package:internmeet_mobile/features/posting/presentation/providers/posting_providers.dart';
import 'package:internmeet_mobile/features/report/domain/usecases/get_acceptance_rate_use_case.dart';
import 'package:internmeet_mobile/features/report/domain/usecases/get_company_status_distribution_use_case.dart';
import 'package:internmeet_mobile/features/report/domain/usecases/get_most_applied_postings_use_case.dart';
import 'package:internmeet_mobile/features/report/domain/usecases/get_new_application_count_use_case.dart';
import 'package:internmeet_mobile/features/report/domain/usecases/get_sector_distribution_use_case.dart';
import 'package:internmeet_mobile/features/report/domain/usecases/get_system_count_use_case.dart';
import 'package:internmeet_mobile/features/report/presentation/providers/report_providers.dart';
import 'package:internmeet_mobile/features/report/presentation/widgets/company_report_view.dart';
import 'package:internmeet_mobile/features/report/presentation/widgets/student_report_view.dart';
import 'package:internmeet_mobile/features/report/presentation/widgets/system_report_view.dart';
import 'package:internmeet_mobile/features/system_data/domain/entities/lookup_item.dart';

import '../application/fake_application_repository.dart';
import '../company/fake_company_repository.dart';
import '../interview/fake_interview_repository.dart';
import '../posting/fake_posting_repository.dart';
import '../system_data/fake_lookup_repository.dart';
import 'fake_report_repository.dart';

void main() {
  const noData = 'Rapor oluşturmak için yeterli veri yok.';
  late FakePostingRepository postings;
  late FakeApplicationRepository applications;
  late FakeInterviewRepository interviews;
  late FakeReportRepository reports;
  setUp(() {
    postings = FakePostingRepository();
    applications = FakeApplicationRepository();
    interviews = FakeInterviewRepository();
    reports = FakeReportRepository();
  });

  /// Bütün grafikleri dolduran örnek veri.
  void fill() {
    reports
      ..statusCounts.addAll({
        ApplicationStatus.reviewing: 6,
        ApplicationStatus.interview: 3,
        ApplicationStatus.accepted: 3,
        ApplicationStatus.rejected: 1,
        ApplicationStatus.withdrawn: 2,
      })
      ..sectorCounts.addAll({'s0': 9, 's1': 6, 's2': 4, 's3': 3, 's4': 2, 's5': 1, 's6': 1});
    final sample = [
      samplePosting(id: 'a', applicationCount: 12),
      samplePosting(id: 'b', title: 'Veri Bilimi ve Yapay Zekâ Uzun Dönem Stajyeri', applicationCount: 7),
      samplePosting(id: 'c', title: 'Web Stajyeri', applicationCount: 1),
    ];
    reports.postings.addAll(sample);
    postings.postings.addAll([...sample, samplePosting(id: 'd', title: 'Başvurusuz ilan')]);
    applications.applications.addAll([
      sampleApplication(ApplicationStatus.interview, id: 'a', postingId: 'p2'),
      sampleApplication(ApplicationStatus.rejected, id: 'b', postingId: 'p3'),
      sampleApplication(ApplicationStatus.accepted, id: 'c', postingId: 'p4'),
      sampleApplication(ApplicationStatus.pending, id: 'd', postingId: 'p5'),
    ]);
    interviews.interviews.addAll([
      sampleInterview(id: 'x'),
      sampleInterview(id: 'y', status: InterviewStatus.cancelled),
    ]);
  }

  Future<void> open(
    WidgetTester tester,
    AppRole role, {
    String? companyId = 'c1',
    Size size = const Size(400, 1600),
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
      watchMyApplicationsUseCaseProvider.overrideWithValue(WatchMyApplicationsUseCase(applications)),
      watchMyInterviewsUseCaseProvider.overrideWithValue(WatchMyInterviewsUseCase(interviews)),
      watchCompanyPostingsUseCaseProvider.overrideWithValue(WatchCompanyPostingsUseCase(postings)),
      watchMyCompanyUseCaseProvider.overrideWithValue(
          WatchMyCompanyUseCase(FakeCompanyRepository([sampleCompany(CompanyStatus.approved)]))),
      getSystemCountUseCaseProvider.overrideWithValue(GetSystemCountUseCase(reports)),
      getNewApplicationCountUseCaseProvider.overrideWithValue(GetNewApplicationCountUseCase(reports)),
      getAcceptanceRateUseCaseProvider.overrideWithValue(GetAcceptanceRateUseCase(reports)),
      getMostAppliedPostingsUseCaseProvider.overrideWithValue(GetMostAppliedPostingsUseCase(reports)),
      getCompanyStatusDistributionUseCaseProvider
          .overrideWithValue(GetCompanyStatusDistributionUseCase(reports)),
      getSectorDistributionUseCaseProvider.overrideWithValue(GetSectorDistributionUseCase(
          reports,
          FakeLookupRepository([
            for (final (i, name) in const [
              'Yazılım', 'Finans', 'Sağlık', 'Eğitim', 'Otomotiv', 'Turizm', 'Enerji', //
            ].indexed)
              Sector(id: 's$i', name: name, order: i),
          ]))),
    ]);
    addTearDown(container.dispose);
    container.listen(currentUserProvider, (_, _) {}); // gerçek uygulamada oturum bunu hep dinler
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const App()));
    await tester.pumpAndSettle();
    container.read(appRouterProvider).go(AppRoutes.reports);
    await tester.pumpAndSettle();
  }

  Finder stat(String label, String value) =>
      find.descendant(of: find.widgetWithText(StatCard, label), matching: find.text(value));

  testWidgets('admin ve kariyer merkezi sistem geneli raporu görür (FR-REP-01, FR-REP-02)', (tester) async {
    fill();
    for (final role in [AppRole.admin, AppRole.careerCenter]) {
      await open(tester, role);
      expect(find.byType(SystemReportView), findsOneWidget, reason: role.code);
      expect(stat('Öğrenci', '40'), findsOneWidget);
      expect(stat('Kabul oranı', '%75'), findsOneWidget);
      expect(find.text('Yazılım'), findsOneWidget);
      expect(find.text('Diğer'), findsOneWidget); // 6. ve 7. sektör
      expect(find.text('Mobil Uygulama Stajyeri · Test Yazılım A.Ş.'), findsOneWidget);
      expect(find.byType(PieChart), findsOneWidget);
      expect(find.byType(BarChart), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('öğrenci yalnızca kendi istatistiklerini görür (T-REP-02, REP-R4)', (tester) async {
    fill();
    await open(tester, AppRole.student);
    expect(find.byType(StudentReportView), findsOneWidget);
    expect(find.byType(SystemReportView), findsNothing);
    expect(stat('Toplam başvuru', '4'), findsOneWidget);
    expect(stat('Mülakat', '1'), findsOneWidget); // iptal edilen sayılmaz
    expect(stat('Kabul', '1'), findsOneWidget);
    expect(find.text('%25'), findsNWidgets(4));
    expect(reports.requestedCompanies, isEmpty);
  });

  testWidgets('şirket yalnızca kendi ilan ve başvurularını görür (FR-REP-03, REP-R4)', (tester) async {
    fill();
    await open(tester, AppRole.company);
    expect(find.byType(CompanyReportView), findsOneWidget);
    expect(find.byType(SystemReportView), findsNothing);
    expect(find.text('Web Stajyeri'), findsOneWidget);
    expect(find.text('Başvurusuz ilan'), findsNothing);
    expect(find.text('İnceleniyor'), findsOneWidget);
    expect(reports.requestedCompanies.toSet(), {'c1'}); // ana sayfa da kendi sayısını ister
  });

  testWidgets('şirket bilgisi yoksa profile yönlendirir', (tester) async {
    await open(tester, AppRole.company, companyId: null);
    expect(find.text('Şirket profiline git'), findsOneWidget);
  });

  testWidgets('veri yokken grafik yerine açıklama görünür (T-REP-03, REP-R5)', (tester) async {
    reports.newApplications = 0;
    await open(tester, AppRole.admin);
    expect(find.text(noData), findsNWidgets(2));
    expect(stat('Kabul oranı', '–'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await open(tester, AppRole.company);
    expect(find.text(noData), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
    await open(tester, AppRole.student);
    expect(find.text(noData), findsOneWidget);
    expect(find.byType(PieChart), findsNothing);
  });

  testWidgets('bir grafik yüklenemezse diğerleri görünür, tekrar denenir', (tester) async {
    fill();
    reports.sectorFailure = const NetworkFailure();
    await open(tester, AppRole.admin);
    expect(find.text('İnternet bağlantısı yok.'), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
    reports.sectorFailure = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.byType(PieChart), findsOneWidget);
  });

  for (final role in [AppRole.student, AppRole.company, AppRole.admin]) {
    testWidgets('küçük ekran ve büyük yazıda taşma olmaz: ${role.code} (NFR-04)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      fill();
      await open(tester, role, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
    });
  }
}
