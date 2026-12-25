import 'dart:convert';
import 'dart:io';

import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/system_data/data/models/lookup_models.dart';
import 'package:internmeet_mobile/features/system_data/domain/entities/lookup_item.dart';
import 'package:internmeet_mobile/features/system_data/domain/repositories/lookup_repository.dart';

/// Bellekte çalışan sahte repository; [FakeLookupRepository.seed] gerçek başlangıç verisini yükler.
class FakeLookupRepository implements LookupRepository {
  FakeLookupRepository(this.items);

  factory FakeLookupRepository.seed() {
    final json = jsonDecode(File('tool/seed/seed_data.json').readAsStringSync()) as Map<String, dynamic>;
    List<LookupItem> read(String key, LookupItem Function(String, Map<String, dynamic>) parse) => [
          for (final entry in (json[key] as Map<String, dynamic>).entries)
            parse(entry.key, entry.value as Map<String, dynamic>),
        ];
    return FakeLookupRepository([
      ...read('sectors', SectorModel.fromFirestore),
      ...read('cities', CityModel.fromFirestore),
      ...read('universities', UniversityModel.fromFirestore),
      ...read('skills', SkillModel.fromFirestore),
    ]);
  }

  final List<LookupItem> items;
  Failure? nextFailure;
  int reads = 0;
  final saved = <LookupItem>[];

  Future<Result<List<T>>> _get<T extends LookupItem>() async {
    reads++;
    return nextFailure == null ? Success(items.whereType<T>().toList()) : Error(nextFailure!);
  }

  @override
  Future<Result<List<Sector>>> getSectors() => _get();
  @override
  Future<Result<List<City>>> getCities() => _get();
  @override
  Future<Result<List<University>>> getUniversities() => _get();
  @override
  Future<Result<List<Skill>>> getSkills() => _get();

  @override
  Future<Result<void>> save(LookupItem item) async {
    if (nextFailure != null) return Error(nextFailure!);
    saved.add(item);
    items.add(item);
    return const Success(null);
  }

  @override
  Future<Result<void>> setActive(LookupItem item, {required bool isActive}) async {
    if (nextFailure != null) return Error(nextFailure!);
    final sector = item as Sector;
    items[items.indexOf(item)] =
        Sector(id: sector.id, name: sector.name, order: sector.order, isActive: isActive);
    return const Success(null);
  }
}
