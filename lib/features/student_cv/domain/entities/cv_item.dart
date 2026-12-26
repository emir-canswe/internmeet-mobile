import 'package:equatable/equatable.dart';

import 'cv_section.dart';

part 'certificate.dart';
part 'education.dart';
part 'experience.dart';
part 'student_language.dart';
part 'student_skill.dart';

/// CV'ye eklenip silinebilen kayıtların ortak üst sınıfı. Kaydetme ve silme bu sınıf üzerinden tek yerde
/// yapılır; her bölüm için ayrı use case gerekmez.
sealed class CvItem extends Equatable {
  const CvItem({required this.id});

  /// Henüz kaydedilmemiş kayıtta boştur.
  final String id;

  bool get isNew => id.isEmpty;

  CvSection get section;
}

/// Firestore'da kodla tutulan seçenekler (ör. `bachelor` → Lisans).
abstract interface class CodedOption {
  String get code;
  String get displayName;
}
