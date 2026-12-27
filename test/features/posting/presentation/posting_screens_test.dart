import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/app.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/router/app_router.dart';
import 'package:internmeet_mobile/core/router/app_routes.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/features/application/domain/usecases/watch_my_applications_use_case.dart';
import 'package:internmeet_mobile/features/application/presentation/providers/application_providers.dart';
import 'package:internmeet_mobile/features/auth/domain/entities/app_user.dart';
import 'package:internmeet_mobile/features/auth/presentation/providers/current_user_provider.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_status.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/watch_my_company_use_case.dart';
import 'package:internmeet_mobile/features/company/presentation/providers/company_providers.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/posting_status.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/saved_posting.dart';
import 'package:internmeet_mobile/features/posting/domain/entities/work_mode.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/change_posting_status_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/create_posting_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/delete_posting_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/get_posting_by_id_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/get_published_postings_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/remove_posting_by_career_center_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/toggle_saved_posting_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/update_posting_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/watch_company_postings_use_case.dart';
import 'package:internmeet_mobile/features/posting/domain/usecases/watch_saved_postings_use_case.dart';
import 'package:internmeet_mobile/features/posting/presentation/providers/posting_providers.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_cv.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_profile.dart';
import 'package:internmeet_mobile/features/student_cv/presentation/providers/cv_providers.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_cities_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_sectors_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_skills_use_case.dart';
import 'package:internmeet_mobile/features/system_data/presentation/providers/lookup_providers.dart';

import '../../application/fake_application_repository.dart';
import '../../company/fake_company_repository.dart';
import '../../system_data/fake_lookup_repository.dart';
import '../fake_posting_repository.dart';

void main() {
  late FakePostingRepository repository;
  late FakeSavedPostingRepository savedRepository;
  setUp(() {
    repository = FakePostingRepository();
    savedRepository = FakeSavedPostingRepository();
  });

  Future<void> open(
    WidgetTester tester,
    String location, {
    AppRole role = AppRole.guest,
    CompanyStatus? company = CompanyStatus.approved,
    bool isCvComplete = true,
    Size size = const Size(400, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final lookups = FakeLookupRepository.seed();
    final companies = FakeCompanyRepository([if (company != null) sampleCompany(company)]);
    final user = role == AppRole.guest
        ? null
        : AppUser(
            uid: 'u1',
            email: 'u1@test.com',
            fullName: 'Ece Su',
            role: role,
            isActive: true,
            companyId: role == AppRole.company && company != null ? 'c1' : null,
          );
    final profile = StudentProfile(
      userId: 'u1',
      fullName: 'Ece Su',
      phone: 'x',
      birthDate: DateTime(2004),
      cityId: 'x',
      universityId: 'x',
      department: 'x',
      grade: 3,
      isCvComplete: isCvComplete,
    );
    final container = ProviderContainer(overrides: [
      sessionProvider.overrideWithValue(user == null ? const Session.guest() : Session(role: role, userId: 'u1')),
      currentUserProvider.overrideWith((ref) => Stream.value(user)),
      watchMyCompanyUseCaseProvider.overrideWithValue(WatchMyCompanyUseCase(companies)),
      myCvProvider.overrideWith((ref) => Stream.value(StudentCv(profile: profile))),
      watchMyApplicationsUseCaseProvider
          .overrideWithValue(WatchMyApplicationsUseCase(FakeApplicationRepository())),
      getSectorsUseCaseProvider.overrideWithValue(GetSectorsUseCase(lookups)),
      getCitiesUseCaseProvider.overrideWithValue(GetCitiesUseCase(lookups)),
      getSkillsUseCaseProvider.overrideWithValue(GetSkillsUseCase(lookups)),
      getPublishedPostingsUseCaseProvider.overrideWithValue(GetPublishedPostingsUseCase(repository)),
      getPostingByIdUseCaseProvider.overrideWithValue(GetPostingByIdUseCase(repository)),
      watchCompanyPostingsUseCaseProvider.overrideWithValue(WatchCompanyPostingsUseCase(repository)),
      createPostingUseCaseProvider.overrideWithValue(CreatePostingUseCase(repository)),
      updatePostingUseCaseProvider.overrideWithValue(UpdatePostingUseCase(repository)),
      changePostingStatusUseCaseProvider.overrideWithValue(ChangePostingStatusUseCase(repository)),
      deletePostingUseCaseProvider.overrideWithValue(DeletePostingUseCase(repository)),
      removePostingByCareerCenterUseCaseProvider
          .overrideWithValue(RemovePostingByCareerCenterUseCase(repository)),
      toggleSavedPostingUseCaseProvider.overrideWithValue(ToggleSavedPostingUseCase(savedRepository)),
      watchSavedPostingsUseCaseProvider.overrideWithValue(WatchSavedPostingsUseCase(savedRepository)),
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

  group('S06 İlan Listesi', () {
    testWidgets('misafir ilanları görür, arar; sonuç yoksa filtreleri temizler (T-POST-06)', (tester) async {
      repository.postings.addAll([
        samplePosting(id: 'p1', title: 'Flutter Stajyeri'),
        samplePosting(id: 'p2', title: 'Muhasebe Stajyeri'),
        samplePosting(id: 'p3', title: 'Gizli Taslak', status: PostingStatus.draft),
      ]);
      await open(tester, AppRoutes.postings);
      expect(find.text('Flutter Stajyeri'), findsOneWidget);
      expect(find.text('Muhasebe Stajyeri'), findsOneWidget);
      expect(find.text('Gizli Taslak'), findsNothing);
      expect(find.byTooltip('Kaydet'), findsNothing); // yalnızca öğrenci kaydeder

      Future<void> search(String text) async {
        await tester.enterText(find.byType(TextField), text);
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
      }

      await search('flutter');
      expect(find.text('Muhasebe Stajyeri'), findsNothing);
      await search('olmayan');
      expect(find.text('Aramanıza uygun ilan bulunamadı.'), findsOneWidget);
      await tap(tester, find.text('Filtreleri temizle'));
      expect(find.text('Muhasebe Stajyeri'), findsOneWidget);
      expect(find.text('olmayan'), findsNothing);
    });

    testWidgets('filtre uygulanır ve etiketten kaldırılır (FR-SRCH-03)', (tester) async {
      repository.postings.addAll([
        samplePosting(id: 'p1', info: samplePostingInfo(title: 'Uzaktan İlan', workMode: WorkMode.remote)),
        samplePosting(id: 'p2', info: samplePostingInfo(title: 'Ofis İlanı', workMode: WorkMode.onsite)),
      ]);
      await open(tester, AppRoutes.postings);
      await tap(tester, find.byTooltip('Filtrele'));
      await tap(tester, find.widgetWithText(ChoiceChip, 'Uzaktan'));
      await tap(tester, find.text('Uygula'));
      expect(find.text('Uzaktan İlan'), findsOneWidget);
      expect(find.text('Ofis İlanı'), findsNothing);
      await tap(tester, find.byTooltip('Kaldır'));
      expect(find.text('Ofis İlanı'), findsOneWidget);
    });

    testWidgets('25 ilanda kaydırınca ikinci sayfa yüklenir (FR-SRCH-04)', (tester) async {
      for (var i = 1; i <= 25; i++) {
        repository.postings.add(samplePosting(id: 'p$i', title: 'Staj İlanı $i'));
      }
      await open(tester, AppRoutes.postings);
      final list = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).last;
      await tester.scrollUntilVisible(find.text('Staj İlanı 25'), 400, scrollable: list);
      expect(find.text('Staj İlanı 25'), findsOneWidget);
    });

    testWidgets('sonraki sayfa yüklenemezse eldeki ilanlar kalır, tekrar denenir', (tester) async {
      for (var i = 1; i <= 25; i++) {
        repository.postings.add(samplePosting(id: 'p$i', title: 'Staj İlanı $i'));
      }
      await open(tester, AppRoutes.postings);
      final list = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).last;
      repository.nextFailure = const NetworkFailure();
      await tester.scrollUntilVisible(find.textContaining('Tekrar dene'), 400, scrollable: list);
      expect(find.text('Staj İlanı 20'), findsOneWidget);
      repository.nextFailure = null;
      await tester.ensureVisible(find.textContaining('Tekrar dene'));
      await tester.pumpAndSettle();
      await tap(tester, find.textContaining('Tekrar dene'));
      await tester.scrollUntilVisible(find.text('Staj İlanı 25'), 400, scrollable: list);
    });

    testWidgets('öğrenci ilanı kaydeder ve kaldırır (FR-SAVE-01)', (tester) async {
      repository.postings.add(samplePosting());
      await open(tester, AppRoutes.postings, role: AppRole.student);
      await tap(tester, find.byTooltip('Kaydet'));
      expect(savedRepository.saved.keys, ['p1']);
      await tap(tester, find.byTooltip('Kayıtlılardan çıkar'));
      expect(savedRepository.saved, isEmpty);
    });
  });

  group('S07 İlan Detayı', () {
    final detail = AppRoutes.postingDetailOf('p1');

    testWidgets('misafir: kontenjan, son tarih ve giriş butonu (FR-POST-06)', (tester) async {
      repository.postings.add(samplePosting(acceptedCount: 1));
      await open(tester, detail);
      expect(find.text('2/3'), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);
      await tap(tester, find.text('Başvurmak için giriş yap'));
      expect(find.text('İlan Detayı'), findsNothing);
    });

    testWidgets('öğrenci: CV eksikse CV\'ye yönlenir', (tester) async {
      repository.postings.add(samplePosting());
      await open(tester, detail, role: AppRole.student, isCvComplete: false);
      expect(find.text('Başvurmak için CV\'ni tamamla'), findsOneWidget);
    });

    testWidgets('öğrenci: CV tamamsa Başvur', (tester) async {
      repository.postings.add(samplePosting());
      await open(tester, detail, role: AppRole.student);
      expect(find.text('Başvur'), findsOneWidget);
    });

    testWidgets('kontenjan doluysa buton pasif', (tester) async {
      repository.postings.add(samplePosting(acceptedCount: 3));
      await open(tester, detail, role: AppRole.student);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Başvurular kapandı')).onPressed, isNull);
    });

    testWidgets('şirket kendi ilanında Düzenle ve Başvuruları gör', (tester) async {
      repository.postings.add(samplePosting());
      await open(tester, detail, role: AppRole.company);
      expect(find.text('Başvuruları gör'), findsOneWidget);
      await tap(tester, find.text('Düzenle'));
      expect(find.text('İlanı Düzenle'), findsOneWidget);
    });

    testWidgets('kariyer merkezi onaylayınca ilan kalkar (FR-POST-07)', (tester) async {
      repository.postings.add(samplePosting());
      await open(tester, detail, role: AppRole.careerCenter);
      await tap(tester, find.text('Yayından kaldır'));
      expect(repository.postings.single.isPublished, isTrue); // önce onay istenir
      await tap(tester, find.text('Kaldır'));
      expect(repository.postings.single.isRemovedByCareerCenter, isTrue);
      expect(find.text('Kariyer merkezi kaldırdı'), findsOneWidget);
      expect(find.text('Yayından kaldır'), findsNothing);
    });
  });

  group('S13 Kayıtlı İlanlar', () {
    setUp(() => savedRepository.saved['p1'] = SavedPosting.of(samplePosting()));

    testWidgets('kaydırınca kalkar, "Geri al" geri getirir (FR-SAVE-02)', (tester) async {
      await open(tester, AppRoutes.savedPostings, role: AppRole.student);
      await tester.drag(find.byType(Dismissible), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(savedRepository.saved, isEmpty);
      expect(find.text('Kaydettiğiniz ilan yok.'), findsOneWidget);
      await tap(tester, find.text('Geri al'));
      expect(savedRepository.saved.keys, ['p1']);
      expect(find.text('Mobil Uygulama Stajyeri'), findsOneWidget);
    });

    testWidgets('kaldırma başarısızsa kart geri gelir', (tester) async {
      await open(tester, AppRoutes.savedPostings, role: AppRole.student);
      savedRepository.nextFailure = const NetworkFailure();
      await tap(tester, find.byTooltip('Kayıtlılardan çıkar'));
      expect(find.text('Mobil Uygulama Stajyeri'), findsOneWidget);
      expect(find.text('İnternet bağlantısı yok.'), findsOneWidget);
    });
  });

  group('S16 İlanlarım', () {
    Future<void> openMine(WidgetTester tester, {CompanyStatus? company = CompanyStatus.approved}) =>
        open(tester, AppRoutes.companyPostings, role: AppRole.company, company: company);

    testWidgets('taslak yayına alınır, kapatılır', (tester) async {
      repository.postings.add(samplePosting(status: PostingStatus.draft));
      await openMine(tester);
      expect(find.text('Yayında ilanınız yok.'), findsOneWidget);
      await tap(tester, find.text('Taslak'));
      await tap(tester, find.byTooltip('İşlemler'));
      await tap(tester, find.text('Yayına al'));
      expect(repository.postings.single.isPublished, isTrue);
      expect(find.text('İlan yayında.'), findsOneWidget);

      await tap(tester, find.text('Yayında'));
      await tap(tester, find.byTooltip('İşlemler'));
      await tap(tester, find.text('Kapat'));
      await tap(tester, find.widgetWithText(FilledButton, 'Kapat'));
      expect(repository.postings.single.status, PostingStatus.closed);
    });

    testWidgets('silme onay ister; başvurusu olan ilanda Sil yoktur (POST-R9)', (tester) async {
      repository.postings.add(samplePosting());
      await openMine(tester);
      await tap(tester, find.byTooltip('İşlemler'));
      await tap(tester, find.text('Sil'));
      await tap(tester, find.widgetWithText(FilledButton, 'Sil'));
      expect(repository.postings, isEmpty);
      expect(find.text('Henüz ilan oluşturmadınız.'), findsOneWidget);
    });

    testWidgets('başvurusu olan ve süresi dolan ilan', (tester) async {
      repository.postings.add(samplePosting(
          applicationCount: 2, info: samplePostingInfo(deadline: DateTime.now().subtract(const Duration(days: 1)))));
      await openMine(tester);
      expect(find.text('Süresi doldu'), findsOneWidget);
      await tap(tester, find.byTooltip('İşlemler'));
      expect(find.text('Sil'), findsNothing);
    });

    testWidgets('şirket bilgisi yoksa profile yönlendirir', (tester) async {
      await openMine(tester, company: null);
      expect(find.text('Şirket profiline git'), findsOneWidget);
      expect(find.text('Yeni ilan'), findsNothing);
    });
  });

  group('S17 İlan Formu', () {
    Future<void> openForm(WidgetTester tester, {CompanyStatus company = CompanyStatus.approved}) => open(
        tester, AppRoutes.postingNew,
        role: AppRole.company, company: company, size: const Size(400, 1700));

    Future<void> fill(WidgetTester tester) async {
      await tester.enterText(field('Başlık'), 'Flutter Stajyeri');
      await tester.enterText(field('Açıklama'), 'Mobil ekibimizle Flutter uygulamaları geliştirecek stajyer arıyoruz.');
      await tap(tester, find.text('Çalışma şekli'));
      await tap(tester, find.text('Hibrit').last);
      await tap(tester, find.text('Staj türü'));
      await tap(tester, find.text('Zorunlu staj').last);
      await tester.enterText(field('Süre (hafta)'), '8');
      await tester.enterText(field('Kontenjan'), '2');
      await tap(tester, find.text('Son başvuru tarihi'));
      await tap(tester, find.text('Tamam'));
    }

    testWidgets('eksik form gönderilmez; dolu form yayınlanır', (tester) async {
      await openForm(tester);
      await tap(tester, find.text('Yayınla'));
      expect(find.text('Çalışma şeklini seçin.'), findsOneWidget);
      expect(repository.postings, isEmpty);

      await fill(tester);
      await tap(tester, find.text('Yayınla'));
      final posting = repository.postings.single;
      expect(posting.isPublished, isTrue);
      expect(posting.info.sectorName, 'Yazılım'); // şirketin sektörü hazır gelir
      expect(posting.info.deadline.hour, 23);
      expect(find.text('İlanlarım'), findsWidgets);
    });

    testWidgets('onaysız şirkette Yayınla pasif, taslak kaydedilir (POST-R2)', (tester) async {
      await openForm(tester, company: CompanyStatus.pending);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Yayınla')).onPressed, isNull);
      await fill(tester);
      await tap(tester, find.text('Taslak kaydet'));
      expect(repository.postings.single.status, PostingStatus.draft);
    });

    testWidgets('yayındaki ilan düzenlenir; kontenjan kabul sayısının altına inmez (POST-R8)', (tester) async {
      repository.postings.add(samplePosting(acceptedCount: 2));
      await open(tester, AppRoutes.postingEditOf('p1'), role: AppRole.company, size: const Size(400, 1700));
      expect(find.text('Yayınla'), findsNothing);
      await tester.enterText(field('Kontenjan'), '1');
      await tap(tester, find.text('Kaydet'));
      expect(find.textContaining('az olamaz'), findsOneWidget);
      await tester.enterText(field('Kontenjan'), '5');
      await tap(tester, find.text('Kaydet'));
      expect(repository.postings.single.info.quota, 5);
      expect(repository.postings.single.isPublished, isTrue);
    });
  });

  for (final (location, role) in [
    (AppRoutes.postings, AppRole.student),
    (AppRoutes.postingDetailOf('p1'), AppRole.company),
    (AppRoutes.savedPostings, AppRole.student),
    (AppRoutes.companyPostings, AppRole.company),
    (AppRoutes.postingEditOf('p1'), AppRole.company),
  ]) {
    testWidgets('küçük ekran ve büyük yazıda taşma olmaz: $location (NFR-04)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final posting = samplePosting(title: 'Uzun Başlıklı Mobil Uygulama Geliştirme Stajyeri');
      repository.postings.add(posting);
      savedRepository.saved['p1'] = SavedPosting.of(posting);
      await open(tester, location, role: role, company: CompanyStatus.pending, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('küçük ekranda ilanı olmayan onaysız şirket (NFR-04)', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, AppRoutes.companyPostings,
        role: AppRole.company, company: CompanyStatus.pending, size: const Size(320, 568));
    expect(tester.takeException(), isNull);
  });
}
