import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // TODO: Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)
  //       and configureDependencies() once `flutterfire configure` is run.
  runApp(const ProviderScope(child: App()));
}
