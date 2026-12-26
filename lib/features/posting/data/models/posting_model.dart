import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/utils/search_keyword_builder.dart';
import '../../domain/entities/internship_type.dart';
import '../../domain/entities/posting.dart';
import '../../domain/entities/posting_info.dart';
import '../../domain/entities/posting_status.dart';
import '../../domain/entities/work_mode.dart';

/// Firestore dokümanı ↔ [Posting] dönüşümleri – docs/04 §3.12.
Posting postingFromFirestore(String id, Map<String, dynamic> data) {
  String text(String field) => data[field] as String? ?? '';
  int number(String field) => (data[field] as num?)?.toInt() ?? 0;
  List<String> texts(String field) => (data[field] as List?)?.whereType<String>().toList() ?? const [];
  return Posting(
    id: id,
    companyId: text('companyId'),
    companyName: text('companyName'),
    info: PostingInfo(
      title: text('title'),
      description: text('description'),
      sectorId: text('sectorId'),
      sectorName: text('sectorName'),
      cityId: text('cityId'),
      cityName: text('cityName'),
      workMode: WorkMode.fromCode(data['workMode'] as String?),
      internshipType: InternshipType.fromCode(data['internshipType'] as String?),
      durationWeeks: number('durationWeeks'),
      quota: number('quota'),
      // Tarihi olmayan bozuk kayıt süresi dolmuş sayılır.
      deadline: (data['deadline'] as Timestamp?)?.toDate() ?? DateTime(2000),
      skillIds: texts('requiredSkillIds'),
      skillNames: texts('requiredSkillNames'),
    ),
    status: PostingStatus.fromCode(data['status'] as String?),
    createdBy: text('createdBy'),
    closedReason: PostingClosedReason.fromCode(data['closedReason'] as String?),
    acceptedCount: number('acceptedCount'),
    applicationCount: number('applicationCount'),
    publishedAt: (data['publishedAt'] as Timestamp?)?.toDate(),
  );
}

/// Formdan gelen alanlar + arama kelimeleri (POST-R4).
Map<String, Object?> postingInfoToFirestore(PostingInfo info, {required String companyName}) => {
      'title': info.title.trim(),
      'description': info.description.trim(),
      'sectorId': info.sectorId,
      'sectorName': info.sectorName,
      'cityId': info.cityId,
      'cityName': info.cityName,
      'workMode': info.workMode.code,
      'internshipType': info.internshipType.code,
      'durationWeeks': info.durationWeeks,
      'quota': info.quota,
      'deadline': Timestamp.fromDate(info.deadline),
      'requiredSkillIds': info.skillIds,
      'requiredSkillNames': info.skillNames,
      'searchKeywords': SearchKeywordBuilder.build(info.title, companyName),
    };
