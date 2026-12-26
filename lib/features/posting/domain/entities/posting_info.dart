import 'package:equatable/equatable.dart';

import 'internship_type.dart';
import 'work_mode.dart';

/// Şirketin ilan formunda girdiği bilgiler (FR-POST-01).
///
/// Durum ve sayaçlar burada yoktur: form yalnızca bu sınıfı gönderdiği için onları değiştiremez.
class PostingInfo extends Equatable {
  const PostingInfo({
    required this.title,
    required this.description,
    required this.sectorId,
    required this.sectorName,
    required this.cityId,
    required this.cityName,
    required this.workMode,
    required this.internshipType,
    required this.durationWeeks,
    required this.quota,
    required this.deadline,
    this.skillIds = const [],
    this.skillNames = const [],
  });

  final String title;
  final String description;
  final String sectorId;
  final String sectorName;
  final String cityId;
  final String cityName;
  final WorkMode workMode;
  final InternshipType internshipType;
  final int durationWeeks;

  /// Kontenjan.
  final int quota;

  /// Son başvuru anı: seçilen günün sonu.
  final DateTime deadline;
  final List<String> skillIds;
  final List<String> skillNames;

  @override
  List<Object?> get props => [
        title, description, sectorId, sectorName, cityId, cityName, workMode, internshipType, //
        durationWeeks, quota, deadline, skillIds, skillNames,
      ];
}
