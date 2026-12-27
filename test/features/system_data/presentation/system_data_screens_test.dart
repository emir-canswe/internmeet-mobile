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
import 'package:internmeet_mobile/features/system_data/domain/entities/lookup_item.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_cities_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_sectors_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_skills_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/get_universities_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/save_lookup_item_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/set_lookup_item_active_use_case.dart';
import 'package:internmeet_mobile/features/system_data/presentation/providers/lookup_admin_controller.dart';
import 'package:internmeet_mobile/features/system_data/presentation/providers/lookup_providers.dart';
import 'package:internmeet_mobile/features/system_data/presentation/widgets/lookup_dropdown.dart';
import 'package:internmeet_mobile/features/system_data/presentation/widgets/skill_multi_select.dart';

import '../fake_lookup_repository.dart';

void main() {
  late FakeLookupRepository repository;
  setUp(() => repository = FakeLookupRepository.seed());

  ProviderContainer createContainer() {
    final container = ProviderContainer(overrides: [
      sessionProvider.overrideWithValue(const Session(role: AppRole.admin, userId: 'a1')),
      currentUserProvider.overrideWith((ref) => Stream.value(const AppUser(
          uid: 'a1', email: 'test@test.com', fullName: 'Ali Veli', role: AppRole.admin, isActive: true))),
      getSectorsUseCaseProvider.overrideWithValue(GetSectorsUseCase(repository)),
      getCitiesUseCaseProvider.overrideWithValue(GetCitiesUseCase(repository)),
      getUniversitiesUseCaseProvider.overrideWithValue(GetUniversitiesUseCase(repository)),
      getSkillsUseCaseProvider.overrideWithValue(GetSkillsUseCase(repository)),
      saveLookupItemUseCaseProvider.overrideWithValue(SaveLookupItemUseCase(repository)),
      setLookupItemActiveUseCaseProvider.overrideWithValue(SetLookupItemActiveUseCase(repository)),
    ]);
    addTearDown(container.dispose);
    return container;
  }

  Future<void> openAdminScreen(WidgetTester tester) async {
    final container = createContainer();
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const App()));
    await tester.pumpAndSettle();
    container.read(appRouterProvider).go(AppRoutes.adminLookups);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.widgetWithText(FilledButton, label);

  group('Seçim alanları', () {
    String? sectorId;
    List<Skill> skills = [];
    final formKey = GlobalKey<FormState>();

    Future<void> openForm(WidgetTester tester) async {
      sectorId = null;
      skills = [];
      await tester.pumpWidget(UncontrolledProviderScope(
        container: createContainer(),
        child: MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => Form(
                key: formKey,
                child: Column(children: [
                  LookupDropdown<Sector>(
                    label: 'Sektör',
                    provider: sectorsProvider,
                    selectedId: sectorId,
                    requiredMessage: 'Sektör seçin.',
                    onChanged: (sector) => setState(() => sectorId = sector.id),
                  ),
                  SkillMultiSelect(
                    selectedIds: {for (final skill in skills) skill.id},
                    onChanged: (value) => setState(() => skills = value),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('arama yapılıp seçilir; ikinci açılışta yeniden okunmaz (SYS-R1)', (tester) async {
      await openForm(tester);
      final reads = repository.reads;
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();
      expect(find.text('Sektör seçin.'), findsOneWidget);

      await tap(tester, find.byType(LookupDropdown<Sector>));
      await tester.enterText(find.byType(TextField), 'YAZILIM');
      await tester.pumpAndSettle();
      await tap(tester, find.widgetWithText(ListTile, 'Yazılım'));
      expect(sectorId, 'sec_software');
      expect(find.text('Yazılım'), findsOneWidget);
      expect(formKey.currentState!.validate(), isTrue);

      await tap(tester, find.byType(LookupDropdown<Sector>));
      expect(repository.reads, reads);
    });

    testWidgets('pasif sektör listede görünmez (T-SYS-01, SYS-R2)', (tester) async {
      final software = repository.items.whereType<Sector>().first;
      await repository.setActive(software, isActive: false);
      await openForm(tester);
      await tap(tester, find.byType(LookupDropdown<Sector>));
      expect(find.text('Finans'), findsOneWidget);
      expect(find.text('Yazılım'), findsNothing);
    });

    testWidgets('birden çok yetenek seçilir ve kaldırılır', (tester) async {
      await openForm(tester);
      await tap(tester, find.text('Yetenek ekle'));
      for (final name in ['Flutter', 'Git']) {
        await tester.enterText(find.byType(TextField), name);
        await tester.pumpAndSettle();
        await tap(tester, find.widgetWithText(CheckboxListTile, name).first);
      }
      await tap(tester, button('Tamam (2)'));
      expect(skills.map((s) => s.name), unorderedEquals(['Flutter', 'Git']));
      await tap(tester, find.byTooltip('Kaldır').first);
      expect(skills, hasLength(1));
    });

    testWidgets('liste yüklenemezse alan bunu söyler, dokununca tekrar dener', (tester) async {
      repository.nextFailure = const NetworkFailure();
      await openForm(tester);
      expect(find.textContaining('Tekrar denemek için dokunun.'), findsOneWidget);
      repository.nextFailure = null;
      await tap(tester, find.byType(LookupDropdown<Sector>));
      expect(find.textContaining('Tekrar denemek için dokunun.'), findsNothing);
    });
  });

  group('S27 – Sabit Veri Yönetimi', () {
    testWidgets('dört sekme de başlangıç verisini gösterir; şehirler salt okunur (SYS-R5)', (tester) async {
      await openAdminScreen(tester);
      expect(find.text('Yazılım'), findsOneWidget);
      await tap(tester, find.text('Şehirler'));
      expect(find.text('Plaka 01'), findsOneWidget);
      expect(find.text('Ekle'), findsNothing);
      expect(find.byType(PopupMenuButton<void Function()>), findsNothing);
      await tap(tester, find.text('Üniversiteler'));
      expect(find.text('Orta Doğu Teknik Üniversitesi'), findsOneWidget);
      expect(find.text('Ankara'), findsWidgets);
      await tap(tester, find.text('Yetenekler'));
      expect(find.text('Flutter'), findsOneWidget);
    });

    testWidgets('yeni sektör eklenince listede görünür; aynı isim reddedilir', (tester) async {
      await openAdminScreen(tester);
      await tap(tester, find.text('Ekle'));
      await tester.enterText(find.widgetWithText(TextFormField, 'Ad'), 'yazılım');
      await tap(tester, button('Kaydet'));
      expect(find.text('Bu isimde bir kayıt zaten var.'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextFormField, 'Ad'), 'Uzay ve Havacılık');
      await tap(tester, button('Kaydet'));
      expect(repository.saved.single.name, 'Uzay ve Havacılık');
      await tester.enterText(find.byType(TextField), 'uzay');
      await tester.pumpAndSettle();
      expect(find.text('Uzay ve Havacılık'), findsOneWidget);
    });

    testWidgets('üniversite eklerken şehir zorunlu', (tester) async {
      await openAdminScreen(tester);
      await tap(tester, find.text('Üniversiteler'));
      await tap(tester, find.text('Ekle'));
      await tester.enterText(find.widgetWithText(TextFormField, 'Ad'), 'Deneme Üniversitesi');
      await tap(tester, button('Kaydet'));
      expect(find.text('Şehir seçin.'), findsOneWidget);
      await tap(tester, find.byType(LookupDropdown<City>));
      await tester.enterText(find.byType(TextField).last, 'canak');
      await tester.pumpAndSettle();
      await tap(tester, find.widgetWithText(ListTile, 'Çanakkale'));
      await tap(tester, button('Kaydet'));
      expect((repository.saved.single as University).cityId, '17');
    });

    testWidgets('onaylanınca pasifleştirilir, sonra yeniden aktifleştirilir (SYS-R3)', (tester) async {
      await openAdminScreen(tester);
      await tap(tester, find.byTooltip('Yazılım işlemleri'));
      await tap(tester, find.text('Pasifleştir'));
      await tap(tester, button('Pasifleştir'));
      expect(find.text('Pasif'), findsOneWidget);
      await tap(tester, find.byTooltip('Yazılım işlemleri'));
      await tap(tester, find.text('Aktifleştir'));
      expect(find.text('Pasif'), findsNothing);
    });

    testWidgets('hata ekranından tekrar denenir', (tester) async {
      repository.nextFailure = const NetworkFailure();
      await openAdminScreen(tester);
      expect(find.text('İnternet bağlantısı yok.'), findsOneWidget);
      repository.nextFailure = null;
      await tap(tester, find.text('Tekrar dene'));
      expect(find.text('Yazılım'), findsOneWidget);
    });

    testWidgets('360 dp telefonda büyük yazıyla taşma yok (NFR-04)', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openAdminScreen(tester);
      for (final tab in ['Üniversiteler', 'Yetenekler']) {
        await tester.ensureVisible(find.text(tab));
        await tester.pumpAndSettle();
        await tap(tester, find.text(tab));
        await tap(tester, find.text('Ekle'));
        await tester.ensureVisible(button('Kaydet'));
        await tester.pumpAndSettle();
        await tap(tester, button('Kaydet'));
        expect(tester.takeException(), isNull, reason: tab);
        await tester.ensureVisible(find.byTooltip('Kapat'));
        await tester.pumpAndSettle();
        await tap(tester, find.byTooltip('Kapat'));
      }
    });
  });
}
