/// Denetim kaydına yazılan işlem – docs/04 §3.22 `action` alanı.
enum AuditAction {
  userRoleChanged('user.role_changed', 'Rol değiştirildi', AuditTargetType.user),
  userDeactivated('user.deactivated', 'Hesap pasifleştirildi', AuditTargetType.user),
  userActivated('user.activated', 'Hesap aktifleştirildi', AuditTargetType.user),
  companyApproved('company.approved', 'Şirket onaylandı', AuditTargetType.company),
  companyRejected('company.rejected', 'Şirket reddedildi', AuditTargetType.company),
  postingRemoved('posting.removed', 'İlan kaldırıldı', AuditTargetType.posting),
  rolePermissionChanged('role.permission_changed', 'Yetki değiştirildi', AuditTargetType.role);

  const AuditAction(this.code, this.displayName, this.targetType);

  /// Firestore'da saklanan değer.
  final String code;

  /// Kullanıcıya gösterilen Türkçe ad.
  final String displayName;

  /// Her işlem tek bir hedef türüne aittir; yanlış eşleşme yazılmasın diye burada sabitlenir.
  final AuditTargetType targetType;

  static AuditAction? fromCode(String? code) {
    for (final a in AuditAction.values) {
      if (a.code == code) return a;
    }
    return null;
  }
}

/// Denetim kaydının hedef türü – docs/04 §3.22 `targetType` alanı.
enum AuditTargetType {
  user('user'),
  company('company'),
  posting('posting'),
  role('role');

  const AuditTargetType(this.code);

  final String code;
}
