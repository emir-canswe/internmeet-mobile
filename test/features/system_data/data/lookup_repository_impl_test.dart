import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internmeet_mobile/core/errors/failure.dart';
import 'package:internmeet_mobile/core/utils/result.dart';
import 'package:internmeet_mobile/features/system_data/data/datasources/lookup_remote_data_source.dart';
import 'package:internmeet_mobile/features/system_data/data/repositories/lookup_repository_impl.dart';
import 'package:internmeet_mobile/features/system_data/domain/entities/lookup_item.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements LookupRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late LookupRepositoryImpl repository;
  setUp(() {
    remote = _MockRemote();
    repository = LookupRepositoryImpl(remote);
    when(() => remote.add(any(), any())).thenAnswer((_) async {});
    when(() => remote.update(any(), any(), any())).thenAnswer((_) async {});
  });

  void documents(String collection, Map<String, Map<String, dynamic>> docs) => when(() => remote.fetchAll(collection))
      .thenAnswer((_) async => [for (final e in docs.entries) (id: e.key, data: e.value)]);
  List<T> data<T>(Result<List<T>> result) => result.when(success: (d) => d, failure: (f) => fail(f.message));

  test('sektörler sırasına, üniversiteler Türk alfabesine, yetenekler kategorisine göre gelir', () async {
    documents('sectors', {
      'b': {'name': 'Finans', 'isActive': false, 'order': 2},
      'a': {'name': 'Yazılım', 'isActive': true, 'order': 1},
    });
    documents('universities', {
      'z': {'name': 'Uludağ', 'isActive': true, 'cityId': '16'},
      'c': {'name': 'Çukurova', 'isActive': true, 'cityId': '01'},
    });
    documents('skills', {
      's': {'name': 'İletişim', 'isActive': true, 'category': 'soft'},
      'g': {'name': 'Git', 'isActive': true, 'category': 'tool'},
      'd': {'name': 'Dart', 'isActive': true, 'category': 'technical'},
    });
    final sectors = data(await repository.getSectors());
    expect(sectors.map((s) => s.name), ['Yazılım', 'Finans']);
    expect(sectors.last.isActive, isFalse);
    expect(data(await repository.getUniversities()).map((u) => u.name), ['Çukurova', 'Uludağ']);
    expect(data(await repository.getSkills()).map((s) => s.name), ['Dart', 'Git', 'İletişim']);
  });

  test('yeni kayıt eklenir, var olan güncellenir; alanlar 04 §3.18–3.21 ile aynı', () async {
    await repository.save(const University(id: '', name: ' Yeni Üni ', cityId: '06'));
    verify(() => remote.add('universities', {'name': 'Yeni Üni', 'isActive': true, 'cityId': '06'})).called(1);

    await repository.save(const Skill(id: 'k1', name: 'Dart', category: SkillCategory.technical));
    verify(() => remote.update('skills', 'k1', {'name': 'Dart', 'isActive': true, 'category': 'technical'})).called(1);
  });

  test('pasifleştirme yalnızca isActive alanını yazar (SYS-R3)', () async {
    await repository.setActive(const Sector(id: 's1', name: 'Finans'), isActive: false);
    verify(() => remote.update('sectors', 's1', {'isActive': false})).called(1);
  });

  test('Firebase hatası Failure\'a çevrilir', () async {
    when(() => remote.fetchAll(any())).thenThrow(FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'));
    expect((await repository.getCities()).when(success: (_) => null, failure: (f) => f), isA<NetworkFailure>());
  });
}
