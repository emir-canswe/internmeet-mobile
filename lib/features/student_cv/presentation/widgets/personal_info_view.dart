import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/app_date_format.dart';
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
        _InfoRow('Üniversite', nameOf(ref.watch(universitiesProvider).value, profile.universityId)),
        _InfoRow('Bölüm', profile.department),
        _InfoRow('Sınıf', gradeText(profile.grade)),
        if (profile.gpa case final gpa?) _InfoRow('GNO', gpaText(gpa)),
        _InfoRow('Şehir', nameOf(ref.watch(citiesProvider).value, profile.cityId)),
        _InfoRow('Telefon', profile.phone),
        _InfoRow('Doğum tarihi', AppDateFormat.date(profile.birthDate)),
        if (profile.linkedinUrl case final url?) _InfoRow('LinkedIn', url),
        if (profile.githubUrl case final url?) _InfoRow('GitHub', url),
        if (profile.about case final about?) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(about, style: text.bodyMedium),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: style?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 3, child: Text(value, style: style?.copyWith(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
