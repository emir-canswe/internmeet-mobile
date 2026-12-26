import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/company.dart';
import '../../domain/entities/company_info.dart';
import '../../domain/entities/company_status.dart';

/// Firestore dokümanı ↔ [Company] dönüşümleri – docs/04 §3.10.
Company companyFromFirestore(String id, Map<String, dynamic> data) {
  String text(String field) => data[field] as String? ?? '';
  return Company(
    id: id,
    info: CompanyInfo(
      name: text('name'),
      taxNumber: text('taxNumber'),
      sectorId: text('sectorId'),
      sectorName: text('sectorName'),
      cityId: text('cityId'),
      cityName: text('cityName'),
      address: text('address'),
      employeeCount: text('employeeCount'),
      description: text('description'),
      website: data['website'] as String?,
    ),
    status: CompanyStatus.fromCode(data['status'] as String?),
    ownerId: text('ownerId'),
    rejectionReason: data['rejectionReason'] as String?,
    activePostingCount: (data['activePostingCount'] as num?)?.toInt() ?? 0,
    createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
  );
}

/// Yalnızca şirketin değiştirebildiği alanlar (COMP-R3).
Map<String, Object?> companyInfoToFirestore(CompanyInfo info) => {
      'name': info.name.trim(),
      'taxNumber': info.taxNumber.trim(),
      'sectorId': info.sectorId,
      'sectorName': info.sectorName,
      'cityId': info.cityId,
      'cityName': info.cityName,
      'address': info.address.trim(),
      'employeeCount': info.employeeCount,
      'description': info.description.trim(),
      'website': info.website,
    };

/// `company_members` dokümanının ID'si – docs/04 §3.11.
String companyMemberId(String companyId, String userId) => '${companyId}_$userId';

/// Şirketi kaydeden yetkilinin bağlantı kaydı.
Map<String, Object?> ownerMemberToFirestore({
  required String companyId,
  required String userId,
  required String title,
}) =>
    {
      'companyId': companyId,
      'userId': userId,
      'title': title.trim(),
      'memberRole': 'owner',
      'joinedAt': FieldValue.serverTimestamp(),
    };
