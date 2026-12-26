import 'package:equatable/equatable.dart';

/// Şirket yetkilisinin girdiği bilgiler (FR-COMP-01).
///
/// Durum ve onay alanları burada yoktur: şirket formu yalnızca bu sınıfı gönderdiği için onları
/// değiştiremez (COMP-R3).
class CompanyInfo extends Equatable {
  const CompanyInfo({
    required this.name,
    required this.taxNumber,
    required this.sectorId,
    required this.sectorName,
    required this.cityId,
    required this.cityName,
    required this.address,
    required this.employeeCount,
    required this.description,
    this.website,
  });

  /// Çalışan sayısı aralıkları – docs/04 §3.10.
  static const employeeCounts = ['1-10', '11-50', '51-200', '201-500', '500+'];

  final String name;
  final String taxNumber;
  final String sectorId;
  final String sectorName;
  final String cityId;
  final String cityName;
  final String address;
  final String employeeCount;
  final String description;
  final String? website;

  @override
  List<Object?> get props =>
      [name, taxNumber, sectorId, sectorName, cityId, cityName, address, employeeCount, description, website];
}
