import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'error_view.dart';

/// Firebase başlatılamadığında asıl uygulamanın yerine gösterilen basit hata ekranı (NFR-03).
/// Router ve provider'lar henüz hazır olmadığı için kendi MaterialApp'ini kurar.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InternMeet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: Scaffold(
        body: ErrorView(
          message: 'Uygulama başlatılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.',
          onRetry: onRetry,
        ),
      ),
    );
  }
}
