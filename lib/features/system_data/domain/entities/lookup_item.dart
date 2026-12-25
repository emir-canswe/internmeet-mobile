import 'package:equatable/equatable.dart';

part 'city.dart';
part 'sector.dart';
part 'skill.dart';
part 'university.dart';

/// Formlarda ve filtrelerde seçilen sabit veri: sektör, şehir, üniversite ya da yetenek.
sealed class LookupItem extends Equatable {
  const LookupItem({required this.id, required this.name, this.isActive = true});

  /// Henüz kaydedilmemiş kayıtta boştur.
  final String id;
  final String name;

  /// Pasif kayıt formlarda gösterilmez ama silinmez (SYS-R2, SYS-R3).
  final bool isActive;

  bool get isNew => id.isEmpty;

  @override
  List<Object?> get props => [id, name, isActive];
}

extension ActiveLookupItems<T extends LookupItem> on Iterable<T> {
  /// SYS-R2: formlarda yalnızca bunlar gösterilir.
  List<T> get active => where((item) => item.isActive).toList();
}
