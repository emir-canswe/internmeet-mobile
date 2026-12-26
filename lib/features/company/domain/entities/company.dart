import 'package:equatable/equatable.dart';

import 'company_info.dart';
import 'company_status.dart';

/// Kayıtlı şirket: girilen bilgiler + sistemin yönettiği alanlar – docs/04 §3.10.
class Company extends Equatable {
  const Company({
    required this.id,
    required this.info,
    required this.status,
    required this.ownerId,
    this.rejectionReason,
    this.activePostingCount = 0,
    this.createdAt,
  });

  final String id;
  final CompanyInfo info;
  final CompanyStatus status;

  /// Şirketi kaydeden yetkili; bildirimler ona gider.
  final String ownerId;

  /// Son reddin gerekçesi. Şirket yeniden gönderse de kalır; yalnızca [CompanyStatus.rejected] iken gösterilir.
  final String? rejectionReason;
  final int activePostingCount;
  final DateTime? createdAt;

  bool get isApproved => status == CompanyStatus.approved;
  bool get isRejected => status == CompanyStatus.rejected;

  @override
  List<Object?> get props => [id, info, status, ownerId, rejectionReason, activePostingCount, createdAt];
}
