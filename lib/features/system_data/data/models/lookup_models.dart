import '../../domain/entities/lookup_item.dart';

/// Firestore dokümanı ↔ entity dönüşümleri – docs/04 §3.18–3.21.
class SectorModel extends Sector {
  const SectorModel({required super.id, required super.name, super.isActive, super.order});

  factory SectorModel.fromFirestore(String id, Map<String, dynamic> data) => SectorModel(
        id: id,
        name: data['name'] as String? ?? '',
        isActive: data['isActive'] as bool? ?? false,
        order: (data['order'] as num?)?.toInt() ?? 0,
      );
}

class CityModel extends City {
  const CityModel({required super.id, required super.name, required super.plateCode});

  factory CityModel.fromFirestore(String id, Map<String, dynamic> data) => CityModel(
        id: id,
        name: data['name'] as String? ?? '',
        plateCode: (data['plateCode'] as num?)?.toInt() ?? 0,
      );
}

class UniversityModel extends University {
  const UniversityModel({required super.id, required super.name, super.isActive, required super.cityId});

  factory UniversityModel.fromFirestore(String id, Map<String, dynamic> data) => UniversityModel(
        id: id,
        name: data['name'] as String? ?? '',
        isActive: data['isActive'] as bool? ?? false,
        cityId: data['cityId'] as String? ?? '',
      );
}

class SkillModel extends Skill {
  const SkillModel({required super.id, required super.name, super.isActive, required super.category});

  factory SkillModel.fromFirestore(String id, Map<String, dynamic> data) => SkillModel(
        id: id,
        name: data['name'] as String? ?? '',
        isActive: data['isActive'] as bool? ?? false,
        category: SkillCategory.fromCode(data['category'] as String?),
      );
}

/// Yazılacak alanlar; doküman ID'si alan olarak yazılmaz.
Map<String, dynamic> lookupToFirestore(LookupItem item) => {
      'name': item.name.trim(),
      ...switch (item) {
        Sector(:final order) => {'isActive': item.isActive, 'order': order},
        City(:final plateCode) => {'plateCode': plateCode},
        University(:final cityId) => {'isActive': item.isActive, 'cityId': cityId},
        Skill(:final category) => {'isActive': item.isActive, 'category': category.code},
      },
    };
