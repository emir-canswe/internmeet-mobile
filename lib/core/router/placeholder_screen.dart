import 'package:flutter/material.dart';

import '../widgets/app_scaffold.dart';
import '../widgets/empty_view.dart';

/// Henüz yazılmamış ekranlar için geçici sayfa. İlgili modül prompt'u çalıştırıldığında
/// router'da gerçek ekranla değiştirilir.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title, this.showNavigation = true});

  final String title;
  final bool showNavigation;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: title,
      showNavigation: showNavigation,
      body: EmptyView(
        icon: Icons.construction_outlined,
        message: '$title ekranı yapım aşamasında.',
      ),
    );
  }
}
