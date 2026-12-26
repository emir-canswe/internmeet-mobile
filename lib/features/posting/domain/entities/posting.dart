import 'package:equatable/equatable.dart';

import 'posting_info.dart';
import 'posting_status.dart';

/// Kayıtlı ilan: girilen bilgiler + sistemin yönettiği alanlar – docs/04 §3.12.
class Posting extends Equatable {
  const Posting({
    required this.id,
    required this.companyId,
    required this.companyName,
    required this.info,
    required this.status,
    required this.createdBy,
    this.closedReason,
    this.acceptedCount = 0,
    this.applicationCount = 0,
    this.publishedAt,
  });

  final String id;
  final String companyId;
  final String companyName;
  final PostingInfo info;
  final PostingStatus status;

  /// İlanı oluşturan şirket yetkilisi.
  final String createdBy;
  final PostingClosedReason? closedReason;
  final int acceptedCount;
  final int applicationCount;
  final DateTime? publishedAt;

  /// Kalan kontenjan (FR-POST-06).
  int get remainingQuota => acceptedCount >= info.quota ? 0 : info.quota - acceptedCount;

  bool get isPublished => status == PostingStatus.published;
  bool get isExpired => isExpiredAt(DateTime.now());

  /// Başvuruya açık mı? Bu hesap yalnızca burada yapılır (POST-R5).
  bool get isOpenForApplication => isOpenAt(DateTime.now());

  bool isOpenAt(DateTime now) => isPublished && remainingQuota > 0 && !isExpiredAt(now);
  bool isExpiredAt(DateTime now) => !info.deadline.isAfter(now);

  /// Kariyer merkezinin kaldırdığı ilanı şirket yeniden yayınlayamaz (FR-POST-07).
  bool get isRemovedByCareerCenter => closedReason == PostingClosedReason.byCareerCenter;

  /// Başvurusu olan ilan silinemez, yalnızca kapatılır (POST-R9).
  bool get canBeDeleted => applicationCount == 0;

  @override
  List<Object?> get props => [
        id, companyId, companyName, info, status, createdBy, closedReason, //
        acceptedCount, applicationCount, publishedAt,
      ];
}
