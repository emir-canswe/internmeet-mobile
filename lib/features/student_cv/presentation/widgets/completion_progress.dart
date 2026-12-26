import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/cv_section.dart';
import '../../domain/entities/student_cv.dart';
import '../../domain/services/cv_completion_calculator.dart';

/// Doluluk yüzdesi ve başvuru için eksik zorunlu bölümler (FR-CV-07, FR-CV-08).
class CompletionProgress extends StatelessWidget {
  const CompletionProgress({super.key, required this.cv});

  final StudentCv cv;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final brand = Theme.of(context).extension<BrandColors>()!;
    final completion = CvCompletionCalculator.calculate(cv);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: brand.headerGradient,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'CV doluluk oranı',
                  style: text.titleMedium?.copyWith(color: brand.onHeader, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '%${completion.rate}',
                style: text.headlineSmall?.copyWith(color: brand.onHeader, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LinearProgressIndicator(
            value: completion.rate / 100,
            minHeight: 10,
            borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
            color: brand.onHeader,
            backgroundColor: brand.onHeader.withValues(alpha: 0.25),
            semanticsLabel: 'CV doluluk oranı',
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                completion.isComplete ? Icons.check_circle_outline : Icons.info_outline,
                size: 20,
                color: brand.onHeader,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  completion.isComplete ? 'CV tamam. İlanlara başvurabilirsiniz.' : _missingText(),
                  style: text.bodyMedium?.copyWith(color: brand.onHeader),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _missingText() {
    final missing = [
      for (final section in CvCompletionCalculator.missingSections(cv))
        section == CvSection.personal ? 'kişisel bilgiler' : 'en az 1 eğitim',
    ];
    return 'Başvuru yapabilmek için eksik: ${missing.join(' ve ')}.';
  }
}
