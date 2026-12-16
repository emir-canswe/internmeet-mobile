/// Denetim kaydına yazılan işlem – docs/04 §3.22 `action` alanı.
enum AuditAction {
  userRoleChanged('user.role_changed', AuditTargetType.user),
  userDeactivated('user.deactivated', AuditTargetType.user),
  userActivated('user.activated', AuditTargetType.user),
  companyApproved('company.approved', AuditTargetType.company),
  companyRejected('company.rejected', AuditTargetType.company),
  postingRemoved('posting.removed', AuditTargetType.posting);

  const AuditAction(this.code, this.targetType);

  /// Firestore'da saklanan değer.
  final String code;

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
  posting('posting');

  const AuditTargetType(this.code);

  final String code;
}
