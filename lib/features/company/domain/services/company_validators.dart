import '../../../../core/utils/validators.dart';
import '../entities/company_info.dart';

/// Şirket doğrulama kuralları – docs/modules/company-management.md §8. Form ve use case'ler kullanır.
/// Hata yoksa null, varsa Türkçe mesaj döner.
class CompanyValidators {
  const CompanyValidators._();

  static const maxDescriptionLength = 2000;
  static const minReasonLength = 10;
  static const maxReasonLength = 1000;

  static final _taxNumber = RegExp(r'^\d{10}$');

  static String? name(String? value) => _length(value, 'Şirket adı', min: 2, max: 100);
  static String? address(String? value) => _length(value, 'Adres', min: 5, max: 200);
  static String? memberTitle(String? value) => _length(value, 'Unvan', min: 2, max: 60);
  static String? description(String? value) => _length(value, 'Açıklama', min: 30, max: maxDescriptionLength);
  static String? rejectionReason(String? value) =>
      _length(value, 'Red gerekçesi', min: minReasonLength, max: maxReasonLength);

  static String? taxNumber(String? value) =>
      _taxNumber.hasMatch((value ?? '').trim()) ? null : 'Vergi numarası 10 rakam olmalıdır.';

  static String? info(CompanyInfo info) =>
      name(info.name) ??
      taxNumber(info.taxNumber) ??
      (info.sectorId.isEmpty ? 'Sektör seçin.' : null) ??
      (info.cityId.isEmpty ? 'Şehir seçin.' : null) ??
      address(info.address) ??
      (CompanyInfo.employeeCounts.contains(info.employeeCount) ? null : 'Çalışan sayısını seçin.') ??
      Validators.url(info.website) ??
      description(info.description);

  static String? _length(String? value, String label, {required int min, required int max}) {
    final length = (value ?? '').trim().length;
    return length < min || length > max ? '$label $min-$max karakter olmalıdır.' : null;
  }
}
