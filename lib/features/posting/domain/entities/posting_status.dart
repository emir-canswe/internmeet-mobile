/// İlanın durumu (FR-POST-04).
enum PostingStatus {
  draft('draft'),
  published('published'),
  closed('closed');

  const PostingStatus(this.code);

  /// Firestore'da saklanan değer.
  final String code;

  /// Tanınmayan kod yayında sayılmaz.
  static PostingStatus fromCode(String? code) =>
      values.firstWhere((status) => status.code == code, orElse: () => draft);
}

/// İlanın kapanma nedeni – docs/04 §3.12.
enum PostingClosedReason {
  quotaFull('quota_full', 'Kontenjan doldu'),
  deadline('deadline', 'Süresi doldu'),
  byCompany('by_company', 'Şirket kapattı'),
  byCareerCenter('by_career_center', 'Kariyer merkezi kaldırdı');

  const PostingClosedReason(this.code, this.displayName);

  final String code;
  final String displayName;

  static PostingClosedReason? fromCode(String? code) =>
      values.where((reason) => reason.code == code).firstOrNull;
}
