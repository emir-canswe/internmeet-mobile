import 'package:equatable/equatable.dart';

import 'application.dart';
import 'status_history_entry.dart';

/// Başvuru + durum geçmişi (eskiden yeniye).
class ApplicationDetail extends Equatable {
  const ApplicationDetail({required this.application, required this.history});

  final Application application;
  final List<StatusHistoryEntry> history;

  @override
  List<Object?> get props => [application, history];
}
