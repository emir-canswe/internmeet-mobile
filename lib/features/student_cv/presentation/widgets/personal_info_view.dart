import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../system_data/domain/entities/lookup_item.dart';
import '../../../system_data/presentation/providers/lookup_providers.dart';
import '../../domain/entities/student_profile.dart';
import 'cv_texts.dart';

/// Kişisel bilgilerin salt okunur listesi.
class PersonalInfoView extends ConsumerWidget {
  const PersonalInfoView({super.key, required this.profile});

  final StudentProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    // CV'de yalnızca ID saklanır, ad sabit veriden okunur.
    String nameOf(List<LookupItem>? items, String id) =>
        items?.where((item) => item.id == id).firstOrNull?.name ?? '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(profile.fullName, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSpacing.sm),
        InfoRow('Üniversite', nameOf(ref.watch(universitiesProvider).value, profile.universityId)),
        InfoRow('Bölüm', profile.department),
        InfoRow('Sınıf', gradeText(profile.grade)),
        if (profile.gpa case final gpa?) InfoRow('GNO', gpaText(gpa)),
        InfoRow('Şehir', nameOf(ref.watch(citiesProvider).value, profile.cityId)),
        InfoRow('Telefon', profile.phone),
        InfoRow('Doğum tarihi', AppDateFormat.date(profile.birthDate)),
        if (profile.linkedinUrl case final url?) InfoRow('LinkedIn', url),
        if (profile.githubUrl case final url?) InfoRow('GitHub', url),
        if (profile.about case final about?) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(about, style: text.bodyMedium),
        ],
      ],
    );
  }
}
