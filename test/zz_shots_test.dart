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

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'features/company/fake_company_repository.dart';
import 'features/system_data/fake_lookup_repository.dart';
import 'features/posting/fake_posting_repository.dart';

void main() {
  late FakePostingRepository repository;
  late FakeSavedPostingRepository savedRepository;
  setUpAll(() async {
    const dir = 'C:/Users/Msi/Desktop/another/flutter/bin/cache/artifacts/material_fonts';
    Future<void> load(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final f in files) { loader.addFont(Future.value(ByteData.sublistView(File('$dir/$f').readAsBytesSync()))); }
      await loader.load();
    }
    await load('Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']);
    await load('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });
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


  Future<void> shot(WidgetTester t, String name) => expectLater(find.byType(MaterialApp),
      matchesGoldenFile('C:/Users/Msi/AppData/Local/Temp/claude/s/186176706894/scratchpad/shots/$name.png'));
  void fill() => repository.postings.addAll([
    samplePosting(id: 'p1', applicationCount: 4, acceptedCount: 1),
    samplePosting(id: 'p2', title: 'Veri Analizi Stajyeri', companyName: 'Deniz Lojistik'),
    samplePosting(id: 'p3', title: 'Yazılım Test Stajyeri', companyName: 'Mavi Finans')]);
  testWidgets('1', (t) async { fill(); savedRepository.saved['p2'] = SavedPosting.of(repository.postings[1]); await open(t, AppRoutes.postings, role: AppRole.student); await shot(t, 'i1');
    await tap(t, find.byTooltip('Filtrele')); await tap(t, find.text('Uzaktan').last); await shot(t, 'i2'); });
  testWidgets('2', (t) async { fill(); await open(t, AppRoutes.postingDetailOf('p1'), role: AppRole.student); await shot(t, 'i3'); });
  testWidgets('3', (t) async { fill(); await open(t, AppRoutes.companyPostings, role: AppRole.company); await shot(t, 'i4'); });
  testWidgets('4', (t) async { await open(t, AppRoutes.postingNew, role: AppRole.company, size: const Size(400, 1300)); await shot(t, 'i5'); });
  testWidgets('5', (t) async { fill(); for (final p in repository.postings) { savedRepository.saved[p.id] = SavedPosting.of(p); } await open(t, AppRoutes.savedPostings, role: AppRole.student); await shot(t, 'i6'); });
}
