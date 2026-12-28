/// Modül + işlem bazlı yetkiler – docs/04-database-design.md §3.3.
/// [id] değeri `permissions` koleksiyonundaki doküman ID'si ile aynıdır.
enum Permission {
  cvCreate('cv.create'),
  cvRead('cv.read'),
  cvUpdate('cv.update'),
  cvDelete('cv.delete'),

  companyCreate('company.create'),
  companyRead('company.read'),
  companyUpdate('company.update'),
  companyApprove('company.approve'),

  postingCreate('posting.create'),
  postingRead('posting.read'),
  postingUpdate('posting.update'),
  postingDelete('posting.delete'),

  applicationCreate('application.create'),
  applicationRead('application.read'),
  applicationUpdate('application.update'),

  interviewCreate('interview.create'),
  interviewRead('interview.read'),
  interviewUpdate('interview.update'),

  savedCreate('saved.create'),
  savedRead('saved.read'),
  savedDelete('saved.delete'),

  notificationRead('notification.read'),
  notificationUpdate('notification.update'),
  notificationDelete('notification.delete'),

  userRead('user.read'),
  userUpdate('user.update'),

  roleRead('role.read'),
  roleUpdate('role.update'),

  lookupCreate('lookup.create'),
  lookupRead('lookup.read'),
  lookupUpdate('lookup.update'),

  reportRead('report.read'),

  auditRead('audit.read');

  const Permission(this.id);

  final String id;

  String get module => id.split('.').first;
  String get action => id.split('.').last;

  /// Kullanıcıya gösterilen modül adı (S26).
  String get moduleName => switch (module) {
        'cv' => 'CV',
        'company' => 'Şirket',
        'posting' => 'İlan',
        'application' => 'Başvuru',
        'interview' => 'Mülakat',
        'saved' => 'Kayıtlı ilan',
        'notification' => 'Bildirim',
        'user' => 'Kullanıcı',
        'role' => 'Rol',
        'lookup' => 'Sabit veri',
        'report' => 'Rapor',
        'audit' => 'İşlem kaydı',
        _ => module,
      };

  /// Kullanıcıya gösterilen işlem adı (S26).
  String get actionName => switch (action) {
        'create' => 'Ekle',
        'read' => 'Gör',
        'update' => 'Düzenle',
        'delete' => 'Sil',
        'approve' => 'Onayla',
        _ => action,
      };

  static Permission? fromId(String id) {
    for (final p in Permission.values) {
      if (p.id == id) return p;
    }
    return null;
  }
}
