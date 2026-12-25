import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'core/widgets/startup_error_app.dart';
import 'firebase_options.dart';

/// Açılış sırası: Firebase → bağımlılıklar (get_it) → uygulama.
/// Firebase açılamazsa boş ekran yerine "Tekrar dene" butonlu hata ekranı gösterilir.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await configureDependencies();
  } catch (error, stackTrace) {
    debugPrint('Açılış hatası: $error\n$stackTrace');
    runApp(const StartupErrorApp(onRetry: main));
    return;
  }
  runApp(const ProviderScope(child: App()));
}
