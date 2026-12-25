import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/system_data/domain/entities/lookup_item.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/save_lookup_item_use_case.dart';
import 'package:internmeet_mobile/features/system_data/domain/usecases/set_lookup_item_active_use_case.dart';

import '../fake_lookup_repository.dart';

/// İş kuralları: system-data.md §6.
void main() {
  late FakeLookupRepository repository;
  setUp(() => repository = FakeLookupRepository([
        const Sector(id: 's1', name: 'Yazılım', order: 1),
        const Sector(id: 's2', name: 'Finans', order: 7, isActive: false),
        const Skill(id: 'k1', name: 'Flutter', category: SkillCategory.technical),
        const City(id: '06', name: 'Ankara', plateCode: 6),
      ]));

  Future<Failure?> save(LookupItem item) async =>
      (await SaveLookupItemUseCase(repository)(item)).when(success: (_) => null, failure: (f) => f);

  test('formlarda pasif kayıt yoktur (T-SYS-01)', () {
    expect(repository.items.whereType<Sector>().active.map((s) => s.name), ['Yazılım']);
  });

  test('aynı isimle ikinci yetenek eklenemez, harf büyüklüğü fark etmez (T-SYS-02)', () async {
    final failure = await save(const Skill(id: '', name: ' FLUTTER ', category: SkillCategory.tool));
    expect(failure, const ValidationFailure('Bu isimde bir kayıt zaten var.'));
    expect(repository.saved, isEmpty);
  });

  test('aynı isim pasif kayıttaysa bu söylenir', () async {
    final failure = await save(const Sector(id: '', name: 'finans'));
    expect(failure, isA<ValidationFailure>());
    expect(failure!.message, contains('pasif'));
  });

  test('kayıt kendi adıyla çakışmaz; farklı türler aynı adı taşıyabilir', () async {
    expect(await save(const Sector(id: 's1', name: 'YAZILIM', order: 1)), isNull);
    expect(await save(const Skill(id: '', name: 'Yazılım', category: SkillCategory.technical)), isNull);
  });

  test('yeni sektör listenin sonuna eklenir', () async {
    expect(await save(const Sector(id: '', name: 'Enerji')), isNull);
    expect((repository.saved.single as Sector).order, 8);
  });

  test('boş ve çok uzun ad kabul edilmez', () async {
    expect(await save(const Sector(id: '', name: '  ')), isA<ValidationFailure>());
    expect(await save(Sector(id: '', name: 'a' * 101)), isA<ValidationFailure>());
  });

  test('şehirler değiştirilemez (SYS-R5)', () async {
    const city = City(id: '06', name: 'Ankara', plateCode: 6);
    expect(await save(city), isA<ValidationFailure>());
    final result = await SetLookupItemActiveUseCase(repository)(const SetLookupItemActiveParams(city, isActive: false));
    expect(result, isA<Error<void>>());
  });

  test('liste okunamazsa kayıt yapılmaz', () async {
    repository.nextFailure = const NetworkFailure();
    expect(await save(const Sector(id: '', name: 'Enerji')), isA<NetworkFailure>());
    expect(repository.saved, isEmpty);
  });
}
