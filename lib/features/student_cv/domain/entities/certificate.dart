part of 'cv_item.dart';

/// Sertifika – docs/04 §3.8 (FR-CV-05).
class Certificate extends CvItem {
  const Certificate({
    super.id = '',
    required this.name,
    required this.issuer,
    required this.issueDate,
    this.credentialUrl,
  });

  final String name;

  /// Sertifikayı veren kurum.
  final String issuer;
  final DateTime issueDate;
  final String? credentialUrl;

  @override
  CvSection get section => CvSection.certificate;

  @override
  List<Object?> get props => [id, name, issuer, issueDate, credentialUrl];
}
