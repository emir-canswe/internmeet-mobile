import 'dart:async';

import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/stream_extensions.dart';
import '../../../../core/utils/turkish_text.dart';
import '../../domain/entities/cv_item.dart';
import '../../domain/entities/cv_section.dart';
import '../../domain/entities/student_cv.dart';
import '../../domain/entities/student_profile.dart';
import '../../domain/repositories/cv_repository.dart';
import '../../domain/services/cv_completion_calculator.dart';
import '../datasources/cv_remote_data_source.dart';
import '../models/cv_models.dart';

/// Profil dokümanını ve beş alt koleksiyonu tek [StudentCv]'de birleştirir; hataları Failure'a çevirir.
class CvRepositoryImpl implements CvRepository {
  const CvRepositoryImpl(this._remote);

  final CvRemoteDataSource _remote;

  @override
  Stream<StudentCv> watchCv(String studentId) => combineLatest<Object?>([
        _remote.watchProfile(studentId),
        for (final section in CvSection.itemSections) _remote.watchItems(studentId, cvCollectionOf(section)),
      ]).map((parts) => _toCv(studentId, parts)).transform(
            StreamTransformer.fromHandlers(
              handleError: (error, _, sink) => sink.addError(FirebaseErrorMapper.map(error)),
            ),
          );

  @override
  Future<Result<StudentCv>> getCv(String studentId) => _guard(() async => _toCv(
        studentId,
        await Future.wait<Object?>([
          _remote.fetchProfile(studentId),
          for (final section in CvSection.itemSections) _remote.fetchItems(studentId, cvCollectionOf(section)),
        ]),
      ));

  @override
  Future<Result<void>> saveProfile(StudentProfile profile, CvCompletion completion) => _guard(
        () => _remote.saveProfile(profile.userId, {...profileToFirestore(profile), ..._completionData(completion)}),
      );

  @override
  Future<Result<void>> saveItem(String studentId, CvItem item, CvCompletion completion) => _guard(
        () => _remote.saveItem(
          studentId,
          cvCollectionOf(item.section),
          switch (item) {
            StudentSkill(:final skillId) => skillId, // CV-R5
            _ => item.isNew ? null : item.id,
          },
          cvItemToFirestore(item),
          completion: _completionData(completion),
        ),
      );

  @override
  Future<Result<void>> deleteItem(String studentId, CvItem item, CvCompletion completion) => _guard(
        () => _remote.deleteItem(
          studentId,
          cvCollectionOf(item.section),
          item.id,
          completion: _completionData(completion),
        ),
      );

  static Map<String, Object?> _completionData(CvCompletion completion) =>
      {'completionRate': completion.rate, 'isCvComplete': completion.isComplete};

  /// [parts]: önce profil, sonra [CvSection.itemSections] sırasıyla bölümlerin dokümanları.
  static StudentCv _toCv(String studentId, List<Object?> parts) {
    final profile = parts.first as Map<String, dynamic>?;
    return StudentCv(
      profile: profile == null ? null : profileFromFirestore(studentId, profile),
      items: [
        for (final (index, section) in CvSection.itemSections.indexed)
          ...[
            for (final doc in parts[index + 1]! as List<CvDocument>) cvItemFromFirestore(section, doc.id, doc.data),
          ]..sort(_compare),
      ],
    );
  }

  /// Tarihli kayıtlarda en yeni üstte, diğerlerinde alfabetik.
  static int _compare(CvItem a, CvItem b) => switch ((a, b)) {
        (Education a, Education b) => b.startDate.compareTo(a.startDate),
        (Experience a, Experience b) => b.startDate.compareTo(a.startDate),
        (Certificate a, Certificate b) => b.issueDate.compareTo(a.issueDate),
        (StudentSkill a, StudentSkill b) => TurkishText.compare(a.skillName, b.skillName),
        (StudentLanguage a, StudentLanguage b) => TurkishText.compare(a.language, b.language),
        _ => 0,
      };

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }
}
