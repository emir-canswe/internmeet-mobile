import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/widgets/app_logo.dart';

/// Giriş, kayıt ve şifre sıfırlama ekranlarının ortak düzeni – docs/05 §7 S02–S04:
/// üstte mavi başlık alanı, altta köşeleri yuvarlak beyaz form alanı.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.onBack,
    this.showBackButton = true,
  });

  final String title;
  final String subtitle;
  final Widget child;

  /// Hem üstteki geri oku hem telefonun geri tuşu için.
  final VoidCallback onBack;
  final bool showBackButton;

  /// Tablette form çok genişlemesin (NFR-04).
  static const _maxContentWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    final brand = Theme.of(context).extension<BrandColors>()!;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light, // mavi üzerinde beyaz saat ve pil simgeleri
        child: Scaffold(
          backgroundColor: brand.headerEnd,
          body: DecoratedBox(
            decoration: BoxDecoration(gradient: brand.headerGradient),
            child: CustomScrollView(
              physics: const ClampingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(context, brand)),
                SliverToBoxAdapter(child: _buildSheet(context)),
                // Form kısaysa beyaz alan ekranın altına kadar uzasın.
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // 1 piksel yukarı taşar: iki parçanın arasında ince çizgi görünmesin.
                      Positioned.fill(top: -1, child: ColoredBox(color: Theme.of(context).colorScheme.surface)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, BrandColors brand) {
    final text = Theme.of(context).textTheme;
    return Stack(
      children: [
        _circle(brand, size: 180, top: -50, right: -50),
        _circle(brand, size: 90, top: 90, right: 90),
        SafeArea(
          bottom: false,
          child: _constrained(
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (showBackButton) ...[
                        IconButton(
                          tooltip: 'Geri',
                          onPressed: onBack,
                          color: brand.onHeader,
                          icon: const Icon(Icons.arrow_back),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                      const AppLogo(size: 40),
                      const SizedBox(width: AppSpacing.md),
                      Flexible(
                        child: Text(
                          'InternMeet',
                          style: text.titleLarge?.copyWith(color: brand.onHeader, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: text.headlineMedium?.copyWith(color: brand.onHeader, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    subtitle,
                    style: text.bodyLarge?.copyWith(color: brand.onHeader.withValues(alpha: 0.88)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSheet(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: _constrained(
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xxl,
            AppSpacing.xl,
            AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _constrained(Widget child) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: SizedBox(width: double.infinity, child: child),
        ),
      );

  Widget _circle(BrandColors brand, {required double size, required double top, required double right}) => Positioned(
        top: top,
        right: right,
        child: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: brand.onHeader.withValues(alpha: 0.07)),
          child: SizedBox.square(dimension: size),
        ),
      );
}
