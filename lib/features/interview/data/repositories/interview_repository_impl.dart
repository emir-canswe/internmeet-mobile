import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/batch_writer.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/validators.dart';
import '../../../application/domain/entities/application.dart';
import '../../../application/domain/entities/application_status.dart';
import '../../../notification/domain/entities/notification_factory.dart';
import '../../../notification/domain/repositories/notification_writer.dart';
import '../../domain/entities/interview.dart';
import '../../domain/entities/interview_info.dart';
import '../../domain/entities/interview_result.dart';
import '../../domain/entities/interview_status.dart';
import '../../domain/repositories/interview_repository.dart';
import '../datasources/interview_remote_data_source.dart';
import '../models/interview_model.dart';

/// Mülakat işlemleri – docs/modules/interview.md §6. Kayıt ve bildirim birlikte yazılır (INT-R4).
class InterviewRepositoryImpl implements InterviewRepository {
  const InterviewRepositoryImpl(this._remote, this._notifications, this._transactions);

  final InterviewRemoteDataSource _remote;
  final NotificationWriter _notifications;
  final TransactionRunner _transactions;

  @override
  Stream<List<Interview>> watchOfStudent(String studentId) =>
      _remote.watchOfStudent(studentId).map(_toEntities).handleError(_throwFailure);

  @override
  Stream<List<Interview>> watchOfApplication(InterviewFilter filter) =>
      _remote.watchOfApplication(filter).map(_newestFirst).handleError(_throwFailure);

  @override
  Future<Result<List<Interview>>> getOfApplication(InterviewFilter filter) =>
      _guard(() async => _newestFirst(await _remote.fetchOfApplication(filter)));

  @override
  Future<Result<Interview>> getById(String interviewId) => _guard(() async {
        final data = await _remote.fetchById(interviewId);
        if (data == null) throw const NotFoundFailure();
        return interviewFromFirestore(interviewId, data);
      });

  @override
  Future<Result<void>> schedule(
    Application application,
    InterviewInfo info, {
    required String interviewId,
    required String createdBy,
  }) =>
      _guard(() => _transactions.run((transaction) async {
            await _checkApplication(transaction, application.id);
            transaction.set(
                FirestoreCollections.interviews, interviewId, interviewToFirestore(application, info, createdBy));
            _notifications.addToBatch(
              transaction,
              NotificationFactory.interviewScheduled(
                studentId: application.studentId,
                interviewId: interviewId,
                companyName: application.companyName,
                scheduledAt: info.scheduledAt,
                actorId: createdBy,
              ),
            );
          }));

  @override
  Future<Result<void>> update(Interview interview, InterviewInfo info, {required String changedBy}) =>
      _guard(() => _transactions.run((transaction) async {
            await _checkScheduled(transaction, interview.id);
            await _checkApplication(transaction, interview.applicationId);
            transaction.update(FirestoreCollections.interviews, interview.id, interviewInfoToFirestore(info));
            _notifications.addToBatch(
              transaction,
              NotificationFactory.interviewUpdated(
                studentId: interview.studentId,
                interviewId: interview.id,
                companyName: interview.companyName,
                scheduledAt: info.scheduledAt,
                actorId: changedBy,
              ),
            );
          }));

  @override
  Future<Result<void>> cancel(Interview interview, {required String changedBy}) =>
      _guard(() => _transactions.run((transaction) async {
            await _checkScheduled(transaction, interview.id);
            transaction.update(FirestoreCollections.interviews, interview.id, {
              'status': InterviewStatus.cancelled.code,
              'updatedAt': FieldValue.serverTimestamp(),
            });
            _notifications.addToBatch(
              transaction,
              NotificationFactory.interviewCancelled(
                studentId: interview.studentId,
                interviewId: interview.id,
                companyName: interview.companyName,
                scheduledAt: interview.info.scheduledAt,
                actorId: changedBy,
              ),
            );
          }));

  @override
  Future<Result<void>> recordResult(Interview interview, InterviewResult result, {String? evaluation}) =>
      _guard(() => _transactions.run((transaction) async {
            await _checkScheduled(transaction, interview.id);
            transaction.update(FirestoreCollections.interviews, interview.id, {
              'status': InterviewStatus.completed.code,
              'result': result.code,
              'evaluation': Validators.emptyToNull(evaluation),
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }));

  // ---------- Ortak parçalar ----------

  /// Öğrenci bu arada başvurusunu geri çekmiş olabilir (INT-R1).
  static Future<void> _checkApplication(TransactionScope transaction, String applicationId) async {
    final data = await transaction.get(FirestoreCollections.applications, applicationId);
    if (data?['status'] != ApplicationStatus.interview.code) {
      throw const ValidationFailure('Başvuru artık mülakat aşamasında değil.');
    }
  }

  /// Mülakat bu arada iptal edilmiş ya da sonuçlanmış olabilir.
  static Future<void> _checkScheduled(TransactionScope transaction, String interviewId) async {
    final data = await transaction.get(FirestoreCollections.interviews, interviewId);
    if (data?['status'] != InterviewStatus.scheduled.code) {
      throw const ValidationFailure('Mülakat bu arada iptal edilmiş ya da sonuçlanmış.');
    }
  }

  static List<Interview> _toEntities(List<InterviewDocument> docs) =>
      [for (final doc in docs) interviewFromFirestore(doc.id, doc.data)];

  static List<Interview> _newestFirst(List<InterviewDocument> docs) =>
      _toEntities(docs)..sort((a, b) => b.info.scheduledAt.compareTo(a.info.scheduledAt));

  static void _throwFailure(Object error) => throw FirebaseErrorMapper.map(error);

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }
}
