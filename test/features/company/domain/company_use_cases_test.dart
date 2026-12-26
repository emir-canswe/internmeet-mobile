import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/constants/app_role.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_info.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_status.dart';
import 'package:internmeet_mobile/features/company/domain/services/company_validators.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/create_company_use_case.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/get_company_by_id_use_case.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/reject_company_use_case.dart';
import 'package:internmeet_mobile/features/company/domain/usecases/update_company_use_case.dart';

import '../fake_company_repository.dart';

void main() {
  late FakeCompanyRepository repository;
  setUp(() => repository = FakeCompanyRepository());

  Failure? failureOf<T>(Result<T> result) => result.when(success: (_) => null, failure: (f) => f);

  Future<Failure?> create({String? currentCompanyId, CompanyInfo? info, String title = 'İK Uzmanı'}) async =>
      failureOf(await CreateCompanyUseCase(repository)(CreateCompanyParams(
        ownerId: 'owner1',
        currentCompanyId: currentCompanyId,
        memberTitle: title,
        info: info ?? sampleInfo(),
      )));

  test('yeni şirket onay bekler durumda oluşur (FR-COMP-02)', () async {
    expect(await create(), isNull);
    expect(repository.companies.single.status, CompanyStatus.pending);
  });

  test('şirketi olan kullanıcı ikincisini oluşturamaz (T-COMP-02, COMP-R2)', () async {
    expect(await create(currentCompanyId: 'c1'), isA<ValidationFailure>());
    expect(repository.companies, isEmpty);
  });

  test('geçersiz bilgi ya da unvan kaydedilmez', () async {
    expect(await create(info: sampleInfo(taxNumber: '123')), isA<ValidationFailure>());
    expect(await create(title: ''), isA<ValidationFailure>());
    expect(repository.companies, isEmpty);
  });

  test('gerekçesiz ya da kısa gerekçeli red kabul edilmez (T-COMP-03, COMP-R5)', () async {
    final company = sampleCompany(CompanyStatus.pending);
    repository.companies.add(company);
    Future<Failure?> reject(String reason) async => failureOf(await RejectCompanyUseCase(repository)(
        RejectCompanyParams(company: company, reviewerId: 'k1', reviewerRole: AppRole.careerCenter, reason: reason)));

    for (final reason in ['', '   ', 'kısa', '  kısa        ']) {
      expect(await reject(reason), isA<ValidationFailure>(), reason: '"$reason"');
    }
    expect(repository.companies.single.status, CompanyStatus.pending);
    expect(await reject('Vergi numarası hatalı.'), isNull);
    expect(repository.companies.single.status, CompanyStatus.rejected);
  });

  test('geçersiz güncelleme kaydedilmez', () async {
    final company = sampleCompany(CompanyStatus.approved);
    repository.companies.add(company);
    final result = await UpdateCompanyUseCase(repository)(UpdateCompanyParams(company: company, info: sampleInfo(name: 'A')));
    expect(failureOf(result), isA<ValidationFailure>());
    expect(repository.companies.single, company);
  });

  test('onaysız şirketin sayfası ziyaretçiye "bulunamadı" der', () async {
    repository.nextFailure = const PermissionFailure();
    final failure = failureOf(await GetCompanyByIdUseCase(repository)('c1'));
    expect(failure, isA<NotFoundFailure>());
    expect(failure?.message, 'Şirket bulunamadı veya henüz onaylanmadı.');
  });

  test('doğrulama kuralları (§8)', () {
    expect(CompanyValidators.info(sampleInfo()), isNull);
    expect(CompanyValidators.info(sampleInfo(website: null)), isNull);
    expect(CompanyValidators.info(sampleInfo(website: 'geçersiz adres')), isNotNull);
    expect(CompanyValidators.info(sampleInfo(sector: ('', ''))), 'Sektör seçin.');
    for (final invalid in [null, '', '123456789', '12345678901', '12345abcde']) {
      expect(CompanyValidators.taxNumber(invalid), isNotNull, reason: '$invalid');
    }
    expect(CompanyValidators.description('a' * 29), isNotNull);
    expect(CompanyValidators.description('a' * 30), isNull);
    expect(CompanyValidators.description('a' * 2001), isNotNull);
  });
}
