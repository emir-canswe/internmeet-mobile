import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_role.dart';
import 'application_status.dart';

/// Durum geçmişindeki tek kayıt – docs/04 §3.14 (FR-APP-08).
class StatusHistoryEntry extends Equatable {
  const StatusHistoryEntry({
    required this.toStatus,
    required this.changedByRole,
    this.fromStatus,
    this.note,
    this.changedAt,
  });

  /// İlk kayıtta null.
  final ApplicationStatus? fromStatus;
  final ApplicationStatus toStatus;
  final AppRole changedByRole;

  /// Şirketin açıklaması (ör. red gerekçesi).
  final String? note;
  final DateTime? changedAt;

  @override
  List<Object?> get props => [fromStatus, toStatus, changedByRole, note, changedAt];
}
