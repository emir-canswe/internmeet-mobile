import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Menüdeki rozetin sayısı (FR-NOT-06). Varsayılan 0; `main.dart` bunu bildirim modülünün gerçek
/// sayısıyla değiştirir. Böylece core, bildirim modülünü tanımak zorunda kalmaz (Dependency Inversion).
final unreadNotificationCountProvider = Provider<int>((ref) => 0);
