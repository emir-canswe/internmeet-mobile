import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/app.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/router/app_router.dart';
import 'package:internmeet_mobile/core/router/app_routes.dart';
import 'package:internmeet_mobile/core/session/session.dart';
import 'package:internmeet_mobile/core/widgets/app_date_field.dart';
import 'package:internmeet_mobile/core/widgets/empty_view.dart';
import 'package:internmeet_mobile/features/auth/domain/entities/app_user.dart';
import 'package:internmeet_mobile/features/auth/presentation/providers/current_user_provider.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/cv_item.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/cv_section.dart';
import 'package:internmeet_mobile/features/student_cv/domain/entities/student_cv.dart';
import 'package:internmeet_mobile/features/student_cv/domain/usecases/delete_cv_item_use_case.dart';
import 'package:internmeet_mobile/features/student_cv/domain/usecases/save_cv_item_use_case.dart';
import 'package:internmeet_mobile/features/student_cv/domain/usecases/save_personal_info_use_case.dart';
import 'package:internmeet_mobile/features/student_cv/domain/usecases/watch_my_cv_use_case.dart';
import 'package:internmeet_mobile/features/student_cv/presentation/providers/cv_providers.dart';
import 'package:internmeet_mobile/features/student_cv/presentation/widgets/cv_readonly_view.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_cities_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_skills_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_universities_use_case.dart';
import 'package:internmeet_mobile/features/system_data/presentation/providers/lookup_providers.dart';

import '../../system_data/fake_lookup_repository.dart';
import '../fake_cv_repository.dart';

void main() {
  late FakeCvRepository repository;
  setUp(() => repository = FakeCvRepository());

  ProviderContainer createContainer() {
    final lookups = FakeLookupRepository.seed();
    final container = ProviderContainer(overrides: [
      sessionProvider.overrideWithValue(const Session(role: AppRole.student, userId: 'u1')),
      currentUserProvider.overrideWith((ref) => Stream.value(const AppUser(
            uid: 'u1',
            email: 'ali@test.com',
            fullName: 'Ali Veli',
            role: AppRole.student,
            isActive: true,
          ))),
      getCitiesUseCaseProvider.overrideWithValue(GetCitiesUseCase(lookups)),
      getUniversitiesUseCaseProvider.overrideWithValue(GetUniversitiesUseCase(lookups)),
      getSkillsUseCaseProvider.overrideWithValue(GetSkillsUseCase(lookups)),
      watchMyCvUseCaseProvider.overrideWithValue(WatchMyCvUseCase(repository)),
      savePersonalInfoUseCaseProvider.overrideWithValue(SavePersonalInfoUseCase(repository)),
      saveCvItemUseCaseProvider.overrideWithValue(SaveCvItemUseCase(repository)),
      deleteCvItemUseCaseProvider.overrideWithValue(DeleteCvItemUseCase(repository)),
    ]);
    addTearDown(container.dispose);
    container.listen(currentUserProvider, (_, _) {}); // gerçek uygulamada oturum bunu hep dinler
    return container;
  }

  /// Bütün bölümler tek ekrana sığsın diye uzun bir telefon ekranı kullanılır.
  Future<void> open(WidgetTester tester, String location, {Size size = const Size(400, 2400)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = createContainer();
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

  Future<void> pickFromDropdown(WidgetTester tester, String label, String value) async {
    await tap(tester, find.text(label));
    await tap(tester, find.text(value).last);
  }

  testWidgets('boş CV: %0, her bölümde boş görünüm ve Ekle butonu (T-CV-06)', (tester) async {
    await open(tester, AppRoutes.cvProfile);
    expect(find.text('%0'), findsOneWidget);
    expect(find.text('Başvuru yapabilmek için eksik: kişisel bilgiler ve en az 1 eğitim.'), findsOneWidget);
    expect(find.byType(EmptyView), findsNWidgets(CvSection.values.length));
    expect(find.widgetWithText(FilledButton, 'Ekle'), findsNWidgets(CvSection.values.length));
    expect(find.text('Henüz eğitim bilgisi eklemediniz.'), findsOneWidget);
  });

  testWidgets('kişisel bilgiler yokken eğitim formu açılmaz (CV-R1)', (tester) async {
    await open(tester, AppRoutes.cvProfile);
    await tap(tester, find.widgetWithText(FilledButton, 'Ekle').at(1));
    expect(find.text('Önce kişisel bilgilerinizi kaydedin.'), findsOneWidget);
    expect(find.text('Eğitim Ekle'), findsNothing);
  });

  testWidgets('kişisel bilgiler ve eğitim girilince %50 ve "CV tamam" görünür', (tester) async {
    await open(tester, AppRoutes.cvProfile);
    await tap(tester, find.widgetWithText(FilledButton, 'Ekle').first);

    // Boş form: hatalar alanların altında, kayıt yok.
    await tap(tester, find.text('Kaydet'));
    expect(find.text('Şehir seçin.'), findsOneWidget);
    expect(find.text('Doğum tarihinizi seçin.'), findsOneWidget);
    expect(repository.cv.profile, isNull);

    expect(find.text('Ali Veli'), findsOneWidget); // kayıttaki ad hazır gelir
    await tester.enterText(field('Telefon'), '0555 111 22 33');
    await tester.enterText(field('Bölüm'), 'Bilgisayar Mühendisliği');
    await tester.enterText(field('GitHub (isteğe bağlı)'), 'github.com/ali');
    await tap(tester, find.widgetWithText(AppDateField, 'Doğum tarihi'));
    expect(find.text('Vazgeç'), findsOneWidget); // takvim Türkçe
    await tap(tester, find.text('Tamam'));
    await pickFromList(tester, 'Şehir', 'Ankara');
    await pickFromList(tester, 'Üniversite', 'Orta Doğu Teknik Üniversitesi');
    await pickFromDropdown(tester, 'Sınıf', '3. sınıf');
    await tap(tester, find.text('Kaydet'));

    expect(find.text('%30'), findsOneWidget);
    expect(repository.cv.profile?.phone, '05551112233');
    expect(repository.cv.profile?.githubUrl, 'https://github.com/ali');
    expect(find.text('Orta Doğu Teknik Üniversitesi'), findsOneWidget);

    await tap(tester, find.widgetWithText(FilledButton, 'Ekle').first);
    expect(find.text('Eğitim Ekle'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // önceki sayfanın mesajı kapansın, butonun önünde durmasın
    await tester.pumpAndSettle();
    await tester.enterText(field('Okul adı'), 'ODTÜ');
    await tester.enterText(field('Bölüm'), 'Bilgisayar Mühendisliği');
    await pickFromDropdown(tester, 'Derece', 'Lisans');
    await tap(tester, find.text('Başlangıç tarihi'));
    await tap(tester, find.text('Tamam'));
    await tap(tester, find.text('Kaydet'));
    expect(find.text('Bitiş tarihini seçin ya da "Devam ediyor"u açın.'), findsOneWidget);
    await tap(tester, find.byType(Switch));
    expect(find.text('Bitiş tarihi'), findsNothing);
    await tap(tester, find.text('Kaydet'));

    expect(find.text('%50'), findsOneWidget);
    expect(find.text('CV tamam. İlanlara başvurabilirsiniz.'), findsOneWidget);
    expect((repository.cv.items.single as Education).endDate, isNull);
  });

  testWidgets('eğitim onayla silinir ve CV yeniden eksik olur', (tester) async {
    repository.cv = StudentCv(profile: sampleProfile, items: [sampleEducation]);
    await open(tester, AppRoutes.cvProfile);
    await tap(tester, find.byTooltip('ODTÜ işlemleri'));
    await tap(tester, find.text('Sil'));
    await tap(tester, find.text('Vazgeç'));
    expect(repository.cv.items, hasLength(1));

    await tap(tester, find.byTooltip('ODTÜ işlemleri'));
    await tap(tester, find.text('Sil'));
    await tap(tester, find.widgetWithText(FilledButton, 'Sil'));
    expect(repository.cv.items, isEmpty);
    expect(repository.savedCompletion?.isComplete, isFalse);
    expect(find.text('%30'), findsOneWidget);
  });

  testWidgets('yetenek düzenlenirken yalnızca seviye değişir', (tester) async {
    repository.cv = StudentCv(profile: sampleProfile, items: [sampleSkill('skill_dart')]);
    await open(tester, AppRoutes.cvProfile);
    await tap(tester, find.byTooltip('skill_dart işlemleri'));
    await tap(tester, find.text('Düzenle').last);
    expect(find.text('Yetenek Düzenle'), findsOneWidget);
    await pickFromDropdown(tester, 'Orta', 'İleri');
    await tap(tester, find.text('Kaydet'));
    expect((repository.cv.items.single as StudentSkill).level, SkillLevel.advanced);
  });

  testWidgets('kaydedilmemiş değişiklikte geri basınca sorulur; değişiklik yoksa sorulmaz', (tester) async {
    repository.cv = StudentCv(profile: sampleProfile);
    await open(tester, AppRoutes.cvProfile);
    final addLanguage = find.widgetWithText(FilledButton, 'Ekle').last;
    await tap(tester, addLanguage);
    await tap(tester, find.byType(BackButton));
    expect(find.text('CV Profili'), findsOneWidget);

    await tap(tester, addLanguage);
    await tester.enterText(field('Dil'), 'Almanca');
    await tester.pumpAndSettle();
    await tap(tester, find.byType(BackButton));
    expect(find.text('Değişiklikler kaydedilmedi. Çıkılsın mı?'), findsOneWidget);
    await tap(tester, find.text('Vazgeç'));
    expect(find.text('Almanca'), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('Çık'));
    expect(find.text('CV Profili'), findsOneWidget);
    expect(repository.cv.items, isEmpty);
  });

  testWidgets('kayıt başarısızsa form ve yazılanlar kalır', (tester) async {
    repository.cv = StudentCv(profile: sampleProfile);
    await open(tester, AppRoutes.cvSectionOf('language'));
    await tester.enterText(field('Dil'), 'Almanca');
    await pickFromDropdown(tester, 'Seviye', 'B1');
    repository.nextFailure = const NetworkFailure('İnternet bağlantınızı kontrol edin.');
    await tap(tester, find.text('Kaydet'));
    expect(find.text('İnternet bağlantınızı kontrol edin.'), findsOneWidget);
    expect(find.text('Almanca'), findsOneWidget);
  });

  testWidgets('CV okunamazsa hata ve "Tekrar dene" görünür', (tester) async {
    repository.nextFailure = const NetworkFailure();
    await open(tester, AppRoutes.cvProfile);
    repository.nextFailure = null;
    await tap(tester, find.text('Tekrar dene'));
    expect(find.text('%0'), findsOneWidget);
  });

  testWidgets('bilinmeyen bölüm adresi', (tester) async {
    await open(tester, '/profile/cv/olmayan');
    expect(find.text('Sayfa bulunamadı'), findsOneWidget);
  });

  testWidgets('silinmiş kaydın düzenleme adresi', (tester) async {
    await open(tester, AppRoutes.cvSectionOf('education', id: 'yok'));
    expect(find.text('Kayıt bulunamadı.'), findsOneWidget);
  });

  testWidgets('şirketin gördüğü CV: düzenleme yok, boş bölümler gizli (FR-CV-09)', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cv = StudentCv(profile: sampleProfile, items: [sampleEducation]);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: createContainer(),
      child: MaterialApp(home: Scaffold(body: SingleChildScrollView(child: CvReadonlyView(cv: cv)))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Ali Veli'), findsOneWidget);
    expect(find.text('ODTÜ'), findsOneWidget);
    expect(find.text('Deneyim'), findsNothing);
    expect(find.byType(EmptyView), findsNothing);
    expect(find.byType(PopupMenuButton), findsNothing);
    expect(find.text('Düzenle'), findsNothing);
  });

  for (final location in [
    AppRoutes.cvProfile,
    for (final section in CvSection.values) AppRoutes.cvSectionOf(section.path),
  ]) {
    testWidgets('küçük ekran ve büyük yazıda taşma olmaz: $location (NFR-04)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      repository.cv = StudentCv(profile: sampleProfile, items: [sampleEducation, sampleExperience, sampleCertificate]);
      await open(tester, location, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
    });
  }
}
