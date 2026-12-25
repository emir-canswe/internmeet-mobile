import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/turkish_text.dart';
import '../../domain/entities/lookup_item.dart';
import '../../domain/repositories/lookup_repository.dart';
import '../datasources/lookup_remote_data_source.dart';
import '../models/lookup_models.dart';

/// Listeleri okur ve gösterim sırasına dizer; hataları Failure'a çevirir.
class LookupRepositoryImpl implements LookupRepository {
  const LookupRepositoryImpl(this._remote);

  final LookupRemoteDataSource _remote;

  @override
  Future<Result<List<Sector>>> getSectors() =>
      _fetch(FirestoreCollections.sectors, SectorModel.fromFirestore, (a, b) => a.order.compareTo(b.order));

  @override
  Future<Result<List<City>>> getCities() =>
      _fetch(FirestoreCollections.cities, CityModel.fromFirestore, _byName);

  @override
  Future<Result<List<University>>> getUniversities() =>
      _fetch(FirestoreCollections.universities, UniversityModel.fromFirestore, _byName);

  @override
  Future<Result<List<Skill>>> getSkills() => _fetch(FirestoreCollections.skills, SkillModel.fromFirestore, (a, b) {
        final byCategory = a.category.index.compareTo(b.category.index);
        return byCategory != 0 ? byCategory : _byName(a, b);
      });

  @override
  Future<Result<void>> save(LookupItem item) => _guard(() {
        final data = lookupToFirestore(item);
        return item.isNew
            ? _remote.add(_collectionOf(item), data)
            : _remote.update(_collectionOf(item), item.id, data);
      });

  @override
  Future<Result<void>> setActive(LookupItem item, {required bool isActive}) =>
      _guard(() => _remote.update(_collectionOf(item), item.id, {'isActive': isActive}));

  static int _byName(LookupItem a, LookupItem b) => TurkishText.compare(a.name, b.name);

  static String _collectionOf(LookupItem item) => switch (item) {
        Sector() => FirestoreCollections.sectors,
        City() => FirestoreCollections.cities,
        University() => FirestoreCollections.universities,
        Skill() => FirestoreCollections.skills,
      };

  Future<Result<List<T>>> _fetch<T extends LookupItem>(
    String collection,
    T Function(String id, Map<String, dynamic> data) fromFirestore,
    int Function(T a, T b) compare,
  ) =>
      _guard(() async {
        final documents = await _remote.fetchAll(collection);
        return <T>[for (final doc in documents) fromFirestore(doc.id, doc.data)]..sort(compare);
      });

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }
}
