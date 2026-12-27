import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/di/firebase_emulators.dart';
import 'core/di/injection.dart';
import 'core/session/session.dart';
import 'core/session/unread_notifications.dart';
import 'core/widgets/startup_error_app.dart';
import 'features/auth/presentation/providers/current_user_provider.dart';
import 'features/notification/presentation/providers/notification_providers.dart';
import 'firebase_options.dart';

/// Açılış sırası: Firebase → bağımlılıklar (get_it) → uygulama.
/// Firebase açılamazsa boş ekran yerine "Tekrar dene" butonlu hata ekranı gösterilir.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await connectToEmulatorsIfEnabled();
    await configureDependencies();
  } catch (error, stackTrace) {
    debugPrint('Açılış hatası: $error\n$stackTrace');
    runApp(const StartupErrorApp(onRetry: main));
    return;
  }
  runApp(ProviderScope(
    overrides: [
      sessionProvider.overrideWith(sessionFromAuth),
      unreadNotificationCountProvider.overrideWith(unreadCountFromNotifications),
    ],
    child: const App(),
  ));
}
