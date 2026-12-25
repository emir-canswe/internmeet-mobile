import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/turkish_text.dart';
import '../../../../core/utils/use_case.dart';
import '../entities/lookup_item.dart';
import '../repositories/lookup_repository.dart';

/// Sabit veri ekler ya da günceller (FR-ADM-05).
class SaveLookupItemUseCase implements UseCase<void, LookupItem> {
  const SaveLookupItemUseCase(this._repository);
  final LookupRepository _repository;

  static const maxNameLength = 100;

  static String? validateName(String? value) {
    final length = (value ?? '').trim().length;
    return length < 1 || length > maxNameLength ? 'Ad 1-$maxNameLength karakter olmalıdır.' : null;
  }

  @override
  Future<Result<void>> call(LookupItem item) async {
    final nameError = validateName(item.name);
    if (nameError != null) return Error(ValidationFailure(nameError));

    final Result<List<LookupItem>> current = await switch (item) {
      Sector() => _repository.getSectors(),
      University() => _repository.getUniversities(),
      Skill() => _repository.getSkills(),
      // SYS-R5
      City() => Future.value(const Error(ValidationFailure('Şehirler yalnızca görüntülenebilir.'))),
    };
    return current.when(
      failure: (failure) async => Error(failure),
      success: (items) async {
        final duplicate = _findSameName(items, item);
        if (duplicate != null) return Error(ValidationFailure(_duplicateMessage(duplicate)));
        return _repository.save(_withOrder(item, items));
      },
    );
  }

  /// SYS-R4: kaydın kendisi hariç, aynı isimde başka kayıt var mı?
  LookupItem? _findSameName(List<LookupItem> items, LookupItem item) {
    final key = TurkishText.compareKey(item.name);
    for (final other in items) {
      if (other.id != item.id && TurkishText.compareKey(other.name) == key) return other;
    }
    return null;
  }

  String _duplicateMessage(LookupItem duplicate) => duplicate.isActive
      ? 'Bu isimde bir kayıt zaten var.'
      : 'Bu isimde pasif bir kayıt var. Yenisini eklemek yerine onu aktifleştirin.';

  /// Yeni sektör listenin sonuna eklenir.
  LookupItem _withOrder(LookupItem item, List<LookupItem> items) {
    if (item is! Sector || !item.isNew) return item;
    final last = items.whereType<Sector>().fold(0, (max, sector) => sector.order > max ? sector.order : max);
    return Sector(id: item.id, name: item.name, isActive: item.isActive, order: last + 1);
  }
}
