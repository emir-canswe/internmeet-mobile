import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/app.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/router/app_router.dart';
import 'package:internmeet_mobile/core/router/app_routes.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/features/auth/domain/entities/app_user.dart';
import 'package:internmeet_mobile/features/auth/presentation/providers/current_user_provider.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_status.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/approve_company_use_case.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/create_company_use_case.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/get_company_by_id_use_case.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/reject_company_use_case.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/update_company_use_case.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/watch_companies_by_status_use_case.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/watch_my_company_use_case.dart';
import 'package:internmeet_mobile/features/company/presentation/providers/company_providers.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_status.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/get_company_published_postings_use_case.dart';
import 'package:internmeet_mobile/features/posting/presentation/providers/posting_providers.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_cities_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_sectors_use_case.dart';
import 'package:internmeet_mobile/features/system_data/presentation/providers/lookup_providers.dart';

import '../../posting/fake_posting_repository.dart';
import '../../system_data/fake_lookup_repository.dart';
import '../fake_company_repository.dart';

void main() {
  late FakeCompanyRepository repository;
  late FakePostingRepository postings;
  setUp(() {
    repository = FakeCompanyRepository();
    postings = FakePostingRepository();
  });

  AppUser user(AppRole role, String? companyId) => AppUser(
        uid: 'owner1',
        email: 'ik@test.com',
        fullName: 'Ece Su',
        role: role,
        isActive: true,
        companyId: companyId,
      );

  /// Bütün form tek ekrana sığsın diye uzun bir telefon ekranı kullanılır.
  Future<void> open(
    WidgetTester tester,
    String location, {
    AppRole role = AppRole.company,
    String? companyId = 'c1',
    Size size = const Size(400, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final lookups = FakeLookupRepository.seed();
    final users = StreamController<AppUser?>();
    addTearDown(users.close);
    users.add(role == AppRole.guest ? null : user(role, companyId));
    repository.onCreated = (id) => users.add(user(role, id));

    final container = ProviderContainer(overrides: [
      sessionProvider.overrideWithValue(
          role == AppRole.guest ? const Session.guest() : Session(role: role, userId: 'owner1')),
      currentUserProvider.overrideWith((ref) => users.stream),
      getSectorsUseCaseProvider.overrideWithValue(GetSectorsUseCase(lookups)),
      getCitiesUseCaseProvider.overrideWithValue(GetCitiesUseCase(lookups)),
      createCompanyUseCaseProvider.overrideWithValue(CreateCompanyUseCase(repository)),
      updateCompanyUseCaseProvider.overrideWithValue(UpdateCompanyUseCase(repository)),
      watchMyCompanyUseCaseProvider.overrideWithValue(WatchMyCompanyUseCase(repository)),
      getCompanyByIdUseCaseProvider.overrideWithValue(GetCompanyByIdUseCase(repository)),
      watchCompaniesByStatusUseCaseProvider.overrideWithValue(WatchCompaniesByStatusUseCase(repository)),
      approveCompanyUseCaseProvider.overrideWithValue(ApproveCompanyUseCase(repository)),
      getCompanyPublishedPostingsUseCaseProvider
          .overrideWithValue(GetCompanyPublishedPostingsUseCase(postings)),
      rejectCompanyUseCaseProvider.overrideWithValue(RejectCompanyUseCase(repository)),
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

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> pickFromList(WidgetTester tester, String label, String name) async {
    await tap(tester, find.text(label));
    await tester.enterText(find.byType(TextField).last, name);
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(ListTile, name).first);
  }

  group('S15 Şirket Profili', () {
    testWidgets('ilk kayıt: eksik form gönderilmez; gönderilince "Onay bekleniyor" görünür', (tester) async {
      await open(tester, AppRoutes.companyProfile, companyId: null);
      await tap(tester, find.text('Onaya gönder'));
      expect(find.text('Vergi numarası 10 rakam olmalıdır.'), findsOneWidget);
      expect(find.text('Sektör seçin.'), findsOneWidget);
      expect(repository.companies, isEmpty);

      await tester.enterText(field('Şirket adı'), 'Yeni Şirket');
      await tester.enterText(field('Vergi numarası'), '1234567890');
      await pickFromList(tester, 'Sektör', 'Yazılım');
      await pickFromList(tester, 'Şehir', 'Ankara');
      await tester.enterText(field('Adres'), 'Çankaya');
      await tap(tester, find.text('Çalışan sayısı'));
      await tap(tester, find.text('11-50').last);
      await tester.enterText(field('Web sitesi (isteğe bağlı)'), 'yenisirket.com');
      await tester.enterText(field('Açıklama'), 'Mobil uygulamalar geliştiren bir ekibiz.');
      await tester.enterText(field('Sizin unvanınız'), 'İK Uzmanı');
      await tap(tester, find.text('Onaya gönder'));

      final company = repository.companies.single;
      expect(company.info.sectorName, 'Yazılım');
      expect(company.info.cityId, '06');
      expect(company.info.website, 'https://yenisirket.com');
      expect(repository.createdMemberTitle, 'İK Uzmanı');
      expect(find.text('Onay bekleniyor'), findsOneWidget);
      expect(find.text('Onaya gönder'), findsNothing);
    });

    testWidgets('onaysız şirkette "Onay bekleniyor" banner\'ı görünür (T-COMP-06)', (tester) async {
      repository.companies.add(sampleCompany(CompanyStatus.pending));
      await open(tester, AppRoutes.companyProfile);
      expect(find.text('Onay bekleniyor'), findsOneWidget);
      expect(find.text('Herkese açık sayfayı gör'), findsNothing);
    });

    testWidgets('reddedilen şirket gerekçeyi görür, düzenleyip tekrar gönderir (COMP-R6)', (tester) async {
      repository.companies.add(sampleCompany(CompanyStatus.rejected));
      await open(tester, AppRoutes.companyProfile);
      expect(find.text('Gerekçe: Vergi numarası hatalı.'), findsOneWidget);

      await tap(tester, find.text('Düzenleyip tekrar gönder'));
      expect(field('Sizin unvanınız'), findsNothing);
      await tester.enterText(field('Vergi numarası'), '9876543210');
      await tap(tester, find.text('Tekrar gönder'));
      expect(find.text('Onay bekleniyor'), findsOneWidget);
      expect(find.text('Şirketiniz onaya gönderildi.'), findsOneWidget);
      expect(find.text('9876543210'), findsOneWidget);
      expect(find.text('Şirketi Düzenle'), findsNothing);
    });

    testWidgets('onaylı şirket kendi herkese açık sayfasını açar', (tester) async {
      repository.companies.add(sampleCompany(CompanyStatus.approved));
      await open(tester, AppRoutes.companyProfile);
      expect(find.text('Şirketiniz onaylı'), findsOneWidget);
      await tap(tester, find.text('Herkese açık sayfayı gör'));
      expect(find.text('Açık ilanlar'), findsOneWidget);
    });

    testWidgets('kayıt başarısızsa yazılanlar kalır', (tester) async {
      repository.companies.add(sampleCompany(CompanyStatus.approved));
      await open(tester, AppRoutes.companyProfileEdit);
      await tester.enterText(field('Şirket adı'), 'Başka Ad');
      repository.nextFailure = const NetworkFailure('İnternet bağlantınızı kontrol edin.');
      await tap(tester, find.text('Kaydet'));
      expect(find.text('İnternet bağlantınızı kontrol edin.'), findsOneWidget);
      expect(find.text('Başka Ad'), findsOneWidget);
    });
  });

  group('S21 Şirket Onayları', () {
    Future<void> openApprovals(WidgetTester tester) =>
        open(tester, AppRoutes.companyApprovals, role: AppRole.careerCenter, companyId: null, size: const Size(400, 900));

    testWidgets('bekleyen yoksa boş görünüm', (tester) async {
      await openApprovals(tester);
      expect(find.text('Onay bekleyen şirket yok.'), findsOneWidget);
    });

    testWidgets('onaylanan şirket "Onaylanan" sekmesine geçer', (tester) async {
      repository.companies.add(sampleCompany(CompanyStatus.pending));
      await openApprovals(tester);
      await tap(tester, find.text('Test Yazılım A.Ş.'));
      expect(find.text('1234567890'), findsOneWidget); // inceleyen vergi numarasını görür
      await tap(tester, find.text('Onayla'));
      expect(find.text('Onay bekleyen şirket yok.'), findsOneWidget);
      await tap(tester, find.text('Onaylanan'));
      expect(find.text('Test Yazılım A.Ş.'), findsOneWidget);
      await tap(tester, find.text('Test Yazılım A.Ş.'));
      expect(find.text('Onayla'), findsNothing);
    });

    testWidgets('red için gerekçe zorunlu', (tester) async {
      repository.companies.add(sampleCompany(CompanyStatus.pending));
      await openApprovals(tester);
      await tap(tester, find.text('Test Yazılım A.Ş.'));
      await tap(tester, find.text('Reddet'));
      await tap(tester, find.text('Reddi gönder'));
      expect(find.text('Red gerekçesi 10-1000 karakter olmalıdır.'), findsOneWidget);
      expect(repository.companies.single.status, CompanyStatus.pending);

      await tester.enterText(field('Red gerekçesi'), 'Vergi numarası hatalı.');
      await tap(tester, find.text('Reddi gönder'));
      expect(repository.companies.single.rejectionReason, 'Vergi numarası hatalı.');
      expect(find.text('Onay bekleyen şirket yok.'), findsOneWidget);
    });

    testWidgets('hata sayfanın içinde görünür, sayfa kapanmaz', (tester) async {
      repository.companies.add(sampleCompany(CompanyStatus.pending));
      await openApprovals(tester);
      await tap(tester, find.text('Test Yazılım A.Ş.'));
      repository.nextFailure = const ValidationFailure('Bu şirket daha önce incelenmiş.');
      await tap(tester, find.text('Onayla'));
      expect(find.text('Bu şirket daha önce incelenmiş.'), findsOneWidget);
      expect(find.text('Şirket bilgileri'), findsOneWidget);
    });

    testWidgets('20\'den fazla şirkette "Daha fazla göster" (NFR-05)', (tester) async {
      for (var i = 1; i <= 25; i++) {
        repository.companies.add(sampleCompany(CompanyStatus.pending, id: 'c$i', name: 'Şirket $i'));
      }
      await openApprovals(tester);
      final list = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(find.text('Daha fazla göster'), 300, scrollable: list);
      expect(find.text('Şirket 21'), findsNothing);
      await tap(tester, find.text('Daha fazla göster'));
      await tester.scrollUntilVisible(find.text('Şirket 25'), 300, scrollable: list);
      expect(find.text('Daha fazla göster'), findsNothing);
    });
  });

  group('S08 Şirket Sayfası', () {
    testWidgets('misafir görür; vergi no ve adres gizli (FR-COMP-05)', (tester) async {
      repository.companies.add(sampleCompany(CompanyStatus.approved));
      await open(tester, AppRoutes.companyPublicOf('c1'), role: AppRole.guest);
      expect(find.text('Test Yazılım A.Ş.'), findsOneWidget);
      expect(find.text('Bu şirketin şu an açık ilanı yok.'), findsOneWidget);
      expect(find.text('1234567890'), findsNothing);
      expect(find.text('Çankaya, Ankara'), findsNothing);
    });

    testWidgets('şirketin açık ilanları listelenir; kapalı olan görünmez', (tester) async {
      repository.companies.add(sampleCompany(CompanyStatus.approved));
      postings.postings.addAll([
        samplePosting(id: 'p1', title: 'Flutter Stajyeri'),
        samplePosting(id: 'p2', title: 'Kapalı İlan', status: PostingStatus.closed),
      ]);
      await open(tester, AppRoutes.companyPublicOf('c1'), role: AppRole.guest);
      expect(find.text('Flutter Stajyeri'), findsOneWidget);
      expect(find.text('Kapalı İlan'), findsNothing);
    });

    testWidgets('onaysız şirkette anlaşılır mesaj', (tester) async {
      repository.nextFailure = const PermissionFailure();
      await open(tester, AppRoutes.companyPublicOf('c1'), role: AppRole.guest);
      expect(find.text('Şirket bulunamadı veya henüz onaylanmadı.'), findsOneWidget);
    });
  });

  for (final (location, role, companyId) in [
    (AppRoutes.companyProfile, AppRole.company, null),
    (AppRoutes.companyProfile, AppRole.company, 'c1'),
    (AppRoutes.companyApprovals, AppRole.careerCenter, null),
    (AppRoutes.companyPublicOf('c1'), AppRole.guest, null),
  ]) {
    testWidgets('küçük ekran ve büyük yazıda taşma olmaz: $location $companyId (NFR-04)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      repository.companies.addAll([
        sampleCompany(CompanyStatus.rejected),
        sampleCompany(CompanyStatus.pending, id: 'c2'),
      ]);
      await open(tester, location, role: role, companyId: companyId, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
    });
  }
}
