import 'package:equatable/equatable.dart';

import 'cv_item.dart';
import 'cv_section.dart';
import 'student_profile.dart';

/// Öğrencinin bütün CV'si: kişisel bilgiler + bölümlerdeki kayıtlar.
class StudentCv extends Equatable {
  const StudentCv({this.profile, this.items = const []});

  /// Kişisel bilgiler ilk kez kaydedilene kadar null (CV-R1).
  final StudentProfile? profile;
  final List<CvItem> items;

  List<CvItem> itemsOf(CvSection section) => [for (final item in items) if (item.section == section) item];

  StudentCv withProfile(StudentProfile profile) => StudentCv(profile: profile, items: items);

  /// Kayıt eklenmiş ya da güncellenmiş hali.
  StudentCv withItem(CvItem item) => StudentCv(profile: profile, items: [...withoutItem(item).items, item]);

  StudentCv withoutItem(CvItem item) => StudentCv(
        profile: profile,
        items: [for (final other in items) if (other.section != item.section || other.id != item.id) other],
      );

  @override
  List<Object?> get props => [profile, items];
}
