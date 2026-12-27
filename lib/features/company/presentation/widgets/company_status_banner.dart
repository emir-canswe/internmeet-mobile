import 'package:flutter/material.dart';

import '../../../../core/widgets/icon_badge.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/status_colors.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/company_status.dart';

/// Onay durumunu anlatan kutu (FR-COMP-04). [onResubmit] yalnızca reddedilmiş şirkette gösterilir (COMP-R6).
class CompanyStatusBanner extends StatelessWidget {
  const CompanyStatusBanner({super.key, required this.company, this.onResubmit});

  final Company company;
  final VoidCallback? onResubmit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).extension<StatusColors>()!;
    final (color, icon, title, message) = switch (company.status) {
      CompanyStatus.pending => (
          colors.pending,
          Icons.hourglass_top,
          'Onay bekleniyor',
          'Kariyer merkezi şirketinizi inceliyor. Onaylanana kadar ilan yayınlayamazsınız.',
        ),
      CompanyStatus.approved => (
          colors.success,
          Icons.verified_outlined,
          'Şirketiniz onaylı',
          'Staj ilanı yayınlayabilirsiniz.',
        ),
      CompanyStatus.rejected => (
          colors.danger,
          Icons.cancel_outlined,
          'Şirket başvurunuz reddedildi',
          'Gerekçe: ${company.rejectionReason ?? '-'}',
        ),
    };
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        // Şeffaf renk, gri görünmesin diye kart renginin üzerine karıştırılır.
        color: Color.alphaBlend(color.withValues(alpha: 0.08), Theme.of(context).cardTheme.color!),
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(icon, color: color),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(message, style: text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          if (company.isRejected && onResubmit != null) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton(onPressed: onResubmit, child: const Text('Düzenleyip tekrar gönder')),
          ],
        ],
      ),
    );
  }
}
