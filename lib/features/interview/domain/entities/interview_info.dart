import 'package:equatable/equatable.dart';

import 'interview_type.dart';

/// Şirketin S20 formunda girdiği bilgiler.
class InterviewInfo extends Equatable {
  const InterviewInfo({
    required this.scheduledAt,
    required this.durationMinutes,
    required this.type,
    this.meetingLink,
    this.location,
    this.note,
  });

  final DateTime scheduledAt;
  final int durationMinutes;
  final InterviewType type;

  /// Online mülakatta zorunlu.
  final String? meetingLink;

  /// Yüz yüze mülakatta zorunlu.
  final String? location;
  final String? note;

  @override
  List<Object?> get props => [scheduledAt, durationMinutes, type, meetingLink, location, note];
}
