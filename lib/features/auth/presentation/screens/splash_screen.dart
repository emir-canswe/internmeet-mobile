import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/header_backdrop.dart';

/// S01 – Oturum kontrol edilirken görünür. Nereye gidileceğine router karar verir (`guard`).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final brand = Theme.of(context).extension<BrandColors>()!;
    final text = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(gradient: brand.headerGradient),
          child: HeaderBackdrop(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(size: 96),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'InternMeet',
                    style: text.headlineLarge?.copyWith(color: brand.onHeader, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Stajını bul, geleceğine başla',
                    style: text.bodyLarge?.copyWith(color: brand.onHeader.withValues(alpha: 0.88)),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  CircularProgressIndicator(color: brand.onHeader, strokeWidth: 3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
