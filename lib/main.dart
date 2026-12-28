import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/di/firebase_emulators.dart';
import 'core/di/injection.dart';
import 'core/services/permission_service.dart';
import 'core/session/session.dart';
import 'core/session/unread_notifications.dart';
import 'core/widgets/startup_error_app.dart';
import 'features/auth/presentation/providers/current_user_provider.dart';
import 'features/notification/presentation/providers/notification_providers.dart';
import 'features/role_management/presentation/providers/role_permissions_provider.dart';
import 'firebase_options.dart';

/// Açılış sırası: Firebase → bağımlılıklar (get_it) → uygulama.
/// Firebase açılamazsa boş ekran yerine "Tekrar dene" butonlu hata ekranı gösterilir.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await startServices();
  } catch (error, stackTrace) {
    debugPrint('Açılış hatası: $error\n$stackTrace');
    runApp(const StartupErrorApp(onRetry: main));
    return;
  }
  runApp(buildApp());
}

/// Uçtan uca testler de (integration_test/) uygulamayı bu iki fonksiyonla açar.
Future<void> startServices() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await connectToEmulatorsIfEnabled();
  await configureDependencies();
}

/// core'daki varsayılanlar burada modüllerin gerçek halleriyle değiştirilir (Dependency Inversion).
Widget buildApp() => ProviderScope(
      overrides: [
        sessionProvider.overrideWith(sessionFromAuth),
        permissionServiceProvider.overrideWith(permissionServiceFromRoles),
        unreadNotificationCountProvider.overrideWith(unreadCountFromNotifications),
      ],
      child: const App(),
    );
