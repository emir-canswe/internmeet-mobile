import 'dart:async';

import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_info.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_review.dart';
import 'package:internmeet_mobile/features/company/domain/entities/company_status.dart';
import 'package:internmeet_mobile/features/company/domain/repositories/company_repository.dart';

/// Bellekte çalışan sahte repository; yazılanlar canlı listelere yansır.
class FakeCompanyRepository implements CompanyRepository {
  FakeCompanyRepository([List<Company> companies = const []]) : companies = [...companies];

  final List<Company> companies;
  Failure? nextFailure;
  String? createdMemberTitle;

  /// Şirket oluşunca çağrılır; testte kullanıcının `companyId` alanını doldurur.
  void Function(String companyId)? onCreated;

  final _changes = StreamController<void>.broadcast();

  Stream<T> _watch<T>(T Function() read) async* {
    if (nextFailure != null) throw nextFailure!;
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  Future<Result<void>> _write(void Function() action) async {
    if (nextFailure != null) return Error(nextFailure!);
    action();
    _changes.add(null);
    return const Success(null);
  }

  Company byId(String id) => companies.firstWhere((company) => company.id == id);

  void _replace(Company company) => companies[companies.indexWhere((c) => c.id == company.id)] = company;

  @override
  Future<Result<void>> create({required String ownerId, required String memberTitle, required CompanyInfo info}) =>
      _write(() {
        createdMemberTitle = memberTitle;
        companies.add(Company(id: 'new', info: info, status: CompanyStatus.pending, ownerId: ownerId));
        onCreated?.call('new');
      });

  @override
  Future<Result<void>> update(Company company, CompanyInfo info) => _write(() => _replace(Company(
        id: company.id,
        info: info,
        status: company.isRejected ? CompanyStatus.pending : company.status,
        ownerId: company.ownerId,
        rejectionReason: company.rejectionReason,
      )));

  @override
  Stream<Company> watchById(String companyId) => _watch(() => byId(companyId));

  @override
  Future<Result<Company>> getById(String companyId) async =>
      nextFailure == null ? Success(byId(companyId)) : Error(nextFailure!);

  @override
  Stream<List<Company>> watchByStatus(CompanyStatus status, {required int limit}) =>
      _watch(() => companies.where((company) => company.status == status).take(limit).toList());

  @override
  Future<Result<void>> review(CompanyReview review) => _write(() => _replace(Company(
        id: review.company.id,
        info: review.company.info,
        status: review.newStatus,
        ownerId: review.company.ownerId,
        rejectionReason: review.rejectionReason,
      )));
}

// ---------- Örnek veriler ----------

CompanyInfo sampleInfo({
  String name = 'Test Yazılım A.Ş.',
  String taxNumber = '1234567890',
  (String, String) sector = ('sec_software', 'Yazılım'),
  (String, String) city = ('06', 'Ankara'),
  String? website = 'https://test.com',
}) =>
    CompanyInfo(
      name: name,
      taxNumber: taxNumber,
      sectorId: sector.$1,
      sectorName: sector.$2,
      cityId: city.$1,
      cityName: city.$2,
      address: 'Çankaya, Ankara',
      employeeCount: '11-50',
      description: 'Mobil uygulamalar geliştiren küçük bir yazılım ekibiyiz.',
      website: website,
    );

Company sampleCompany(CompanyStatus status, {String id = 'c1', String? name, int activePostingCount = 0}) => Company(
      id: id,
      info: sampleInfo(name: name ?? 'Test Yazılım A.Ş.'),
      status: status,
      ownerId: 'owner1',
      rejectionReason: status == CompanyStatus.rejected ? 'Vergi numarası hatalı.' : null,
      activePostingCount: activePostingCount,
      createdAt: DateTime(2026, 12, 20),
    );
