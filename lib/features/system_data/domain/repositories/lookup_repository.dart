import '../../../../core/utils/result.dart';
import '../entities/lookup_item.dart';

/// Sabit verilerin sözleşmesi. Listeler pasif kayıtları da içerir, çünkü yönetim ekranı onları da
/// gösterir; formlar `active` ile süzer.
abstract interface class LookupRepository {
  Future<Result<List<Sector>>> getSectors();
  Future<Result<List<City>>> getCities();
  Future<Result<List<University>>> getUniversities();
  Future<Result<List<Skill>>> getSkills();

  /// Yeni kaydı ekler, var olanı günceller. Yalnızca admin.
  Future<Result<void>> save(LookupItem item);

  /// Pasifleştirir ya da yeniden aktifleştirir. Yalnızca admin.
  Future<Result<void>> setActive(LookupItem item, {required bool isActive});
}
