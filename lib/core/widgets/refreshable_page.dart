import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../constants/breakpoints.dart';

/// Kartları alt alta dizen, aşağı çekince yenilenen sayfa gövdesi. Tablette ortada durur.
class RefreshablePage extends StatelessWidget {
  const RefreshablePage({super.key, required this.onRefresh, required this.children});

  /// Sayfadaki bütün verileri yeniden okutur.
  final VoidCallback onRefresh;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(), // içerik kısa olsa da aşağı çekilebilsin
        padding: const EdgeInsets.all(AppSpacing.screen),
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
      ),
    );
  }
}
