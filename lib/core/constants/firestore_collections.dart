/// Firestore koleksiyon adları – docs/04-database-design.md §2.
/// Kodun hiçbir yerinde koleksiyon adı string olarak yazılmaz; yalnızca bu sabitler kullanılır.
class FirestoreCollections {
  const FirestoreCollections._();

  // Üst seviye koleksiyonlar
  static const users = 'users';
  static const roles = 'roles';
  static const permissions = 'permissions';
  static const studentProfiles = 'student_profiles';
  static const companies = 'companies';
  static const companyMembers = 'company_members';
  static const internshipPostings = 'internship_postings';
  static const applications = 'applications';
  static const interviews = 'interviews';
  static const notifications = 'notifications';
  static const sectors = 'sectors';
  static const cities = 'cities';
  static const universities = 'universities';
  static const skills = 'skills';
  static const auditLogs = 'audit_logs';
  static const appSettings = 'app_settings';

  // student_profiles/{uid} alt koleksiyonları
  static const educations = 'educations';
  static const experiences = 'experiences';
  static const studentSkills = 'student_skills';
  static const certificates = 'certificates';
  static const studentLanguages = 'student_languages';

  // applications/{appId} alt koleksiyonu
  static const statusHistory = 'status_history';

  // users/{uid} alt koleksiyonu
  static const savedPostings = 'saved_postings';
}
