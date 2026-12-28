import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/widgets/header_backdrop.dart';
import '../../../../core/widgets/initials_avatar.dart';
import '../../../auth/domain/entities/app_user.dart';

/// Dört ana sayfanın ortak düzeni: mavi selamlama alanı, altında üst köşeleri yuvarlak kart alanı.
/// Aşağı çekince bütün kartlar yenilenir (DASH-R3).
class HomeLayout extends StatelessWidget {
  const HomeLayout({
    super.key,
    required this.user,
    required this.onRefresh,
    required this.children,
    this.headerAction,
  });

  final AppUser user;

  /// Sayfadaki bütün verileri yeniden okutur.
  final VoidCallback onRefresh;
  final List<Widget> children;

  /// Selamlamanın altında duran hızlı erişim (ör. öğrencide ilan arama).
  final Widget? headerAction;

  @override
  Widget build(BuildContext context) {
    final brand = Theme.of(context).extension<BrandColors>()!;
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(), // içerik kısa olsa da aşağı çekilebilsin
        child: Column(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [brand.headerStart, brand.headerEnd],
                ),
              ),
              child: HeaderBackdrop(
                child: _constrained(
                  const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.xl),
                  [_Greeting(user: user), ?headerAction],
                ),
              ),
            ),
            ColoredBox(
              color: brand.headerEnd, // yuvarlak köşelerin arkası
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: _constrained(
                  const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.xl, AppSpacing.screen, AppSpacing.xl),
                  children,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _constrained(EdgeInsets padding, List<Widget> children) => Padding(
        padding: padding,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xl,
              children: children,
            ),
          ),
        ),
      );
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final brand = Theme.of(context).extension<BrandColors>()!;
    final text = Theme.of(context).textTheme;
    return Row(
      spacing: AppSpacing.lg,
      children: [
        InitialsAvatar(
          user.fullName,
          size: 56,
          background: brand.onHeader.withValues(alpha: 0.16),
          foreground: brand.onHeader,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Merhaba, ${user.fullName}',
                style: text.headlineSmall?.copyWith(color: brand.onHeader, fontWeight: FontWeight.w800),
              ),
              Text(
                user.role.displayName,
                style: text.bodyMedium?.copyWith(color: brand.onHeader.withValues(alpha: 0.85)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
