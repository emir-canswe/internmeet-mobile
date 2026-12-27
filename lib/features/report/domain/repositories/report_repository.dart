import '../../../../core/utils/result.dart';
import '../entities/system_count.dart';

abstract interface class ReportRepository {
  /// Yalnızca kariyer merkezi ve yönetici okuyabilir.
  Future<Result<int>> getSystemCount(SystemCount count);

  /// Şirketin henüz bakmadığı (`pending`) başvuru sayısı.
  Future<Result<int>> getNewApplicationCount(String companyId);
}
