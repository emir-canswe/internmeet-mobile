/// Bildirim türü – docs/04 §3.17 `type` alanı.
enum NotificationType {
  applicationStatus('application_status'),
  newApplication('new_application'),
  companyReview('company_review'),
  interview('interview'),
  system('system');

  const NotificationType(this.code);

  /// Firestore'da saklanan değer.
  final String code;

  /// Bilinmeyen kod gelirse `system` kabul edilir (eski/bozuk veri uygulamayı çökertmesin).
  static NotificationType fromCode(String? code) {
    for (final t in NotificationType.values) {
      if (t.code == code) return t;
    }
    return NotificationType.system;
  }
}

/// Bildirime dokununca açılacak kaydın türü – docs/04 §3.17 `relatedType` alanı.
enum NotificationRelatedType {
  application('application'),
  posting('posting'),
  company('company'),
  interview('interview');

  const NotificationRelatedType(this.code);

  final String code;

  static NotificationRelatedType? fromCode(String? code) {
    for (final t in NotificationRelatedType.values) {
      if (t.code == code) return t;
    }
    return null;
  }
}
