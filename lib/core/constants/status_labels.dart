/// Durum kodu → Türkçe etiket eşlemesi – docs/05 §2.2.
///
/// Saf Dart'tır (Flutter'a bağlı değil); hem `StatusChip` widget'ı hem de domain katmanındaki
/// `NotificationFactory` aynı metni kullansın diye tek yerde tutulur.
abstract final class StatusLabels {
  static const Map<String, String> labels = {
    'pending': 'Beklemede',
    'reviewing': 'İnceleniyor',
    'interview': 'Mülakat',
    'accepted': 'Kabul Edildi',
    'approved': 'Onaylı',
    'rejected': 'Reddedildi',
    'withdrawn': 'Geri Çekildi',
    'closed': 'Kapalı',
    'published': 'Yayında',
    'draft': 'Taslak',
  };

  /// Bilinmeyen kod gelirse kodun kendisi döner.
  static String of(String status) => labels[status] ?? status;
}
