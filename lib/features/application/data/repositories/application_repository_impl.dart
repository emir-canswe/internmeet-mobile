import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/batch_writer.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/stream_extensions.dart';
import '../../../notification/domain/entities/notification_factory.dart';
import '../../../notification/domain/repositories/notification_writer.dart';
import '../../../posting/data/models/posting_model.dart';
import '../../../posting/domain/entities/posting.dart';
import '../../../posting/domain/entities/posting_status.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/application_detail.dart';
import '../../domain/entities/application_draft.dart';
import '../../domain/entities/application_status.dart';
import '../../domain/repositories/application_repository.dart';
import '../datasources/application_remote_data_source.dart';
import '../models/application_model.dart';
import '../models/status_history_model.dart';

/// Başvuru işlemleri – docs/modules/application.md §6. Hepsi "ya hepsi ya hiçbiri" yazılır.
class ApplicationRepositoryImpl implements ApplicationRepository {
  const ApplicationRepositoryImpl(this._remote, this._notifications, this._transactions);

  final ApplicationRemoteDataSource _remote;
  final NotificationWriter _notifications;
  final TransactionRunner _transactions;

  @override
  Stream<List<Application>> watchOfStudent(String studentId) =>
      _remote.watchOfStudent(studentId).map(_toEntities).handleError(_throwFailure);

  @override
  Stream<List<Application>> watchOfCompany(String companyId, {String? postingId, required int limit}) => _remote
      .watchOfCompany(companyId, postingId: postingId, limit: limit)
      .map(_toEntities)
      .handleError(_throwFailure);

  @override
  Stream<List<Application>> watchAll({required int limit}) =>
      _remote.watchAll(limit: limit).map(_toEntities).handleError(_throwFailure);

  @override
  Stream<ApplicationDetail> watchDetail(String applicationId) => combineLatest<Object>([
        _remote.watchById(applicationId),
        _remote.watchHistory(applicationId),
      ]).map((values) {
        final application = values[0] as ApplicationDocument;
        final history = values[1] as List<ApplicationDocument>;
        return ApplicationDetail(
          application: applicationFromFirestore(application.id, application.data),
          history: [for (final entry in history) statusHistoryFromFirestore(entry.data)],
        );
      }).handleError(_throwFailure);

  @override
  Future<Result<bool>> hasApplied({required String studentId, required String postingId}) =>
      _guard(() => _remote.exists(studentId: studentId, postingId: postingId));

  // ---------- 6.1 Başvuru yapma ----------

  @override
  Future<Result<void>> apply(ApplicationDraft draft) => _guard(() => _transactions.run((transaction) async {
        // Ekrandaki ilan eskimiş olabilir; kontenjan ve tarih güncel dokümandan kontrol edilir.
        final posting = await _readPostingToApply(transaction, draft.posting.id);
        if (!posting.isOpenForApplication) throw const ValidationFailure(_closedMessage);
        final ownerId = await _readCompanyOwnerId(transaction, posting.companyId);

        final studentId = draft.profile.userId;
        final applicationId = Application.idOf(posting.id, studentId);
        transaction.set(FirestoreCollections.applications, applicationId, applicationToFirestore(draft));
        _addHistory(
          transaction,
          applicationId,
          from: null,
          to: ApplicationStatus.pending,
          changedBy: studentId,
          changedByRole: AppRole.student,
        );
        transaction
          ..update(FirestoreCollections.internshipPostings, posting.id, {
            'applicationCount': FieldValue.increment(1),
          })
          // Şirket bundan sonra öğrencinin CV'sini okuyabilir (FR-CV-09).
          ..update(FirestoreCollections.studentProfiles, studentId, {
            'visibleToCompanyIds': FieldValue.arrayUnion([posting.companyId]),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        _notifications.addToBatch(
          transaction,
          NotificationFactory.newApplication(
            companyOwnerId: ownerId,
            applicationId: applicationId,
            studentName: draft.profile.fullName,
            postingTitle: posting.info.title,
            actorId: studentId,
          ),
        );
      }));

  static const _closedMessage = 'Bu ilan başvuruya kapalı.';

  /// Öğrenci yayında olmayan ilanı okuyamaz; "yetkiniz yok" yerine asıl neden söylenir.
  static Future<Posting> _readPostingToApply(TransactionScope transaction, String postingId) async {
    try {
      return await _readPosting(transaction, postingId);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw const ValidationFailure(_closedMessage);
      rethrow;
    }
  }

  // ---------- 6.2 ve 6.3 Durum değiştirme ve kabul ----------

  @override
  Future<Result<void>> changeStatus(
    Application application,
    ApplicationStatus to, {
    required String changedBy,
    String? note,
  }) =>
      _guard(() => _transactions.run((transaction) async {
            await _checkStatus(transaction, application);
            final posting = to == ApplicationStatus.accepted
                ? await _readPosting(transaction, application.postingId)
                : null;
            if (posting != null) _addAcceptance(transaction, posting);

            _updateStatus(transaction, application, to);
            _addHistory(
              transaction,
              application.id,
              from: application.status,
              to: to,
              changedBy: changedBy,
              changedByRole: AppRole.company,
              note: note,
            );
            _notifications.addToBatch(
              transaction,
              NotificationFactory.applicationStatusChanged(
                studentId: application.studentId,
                applicationId: application.id,
                postingTitle: application.postingTitle,
                newStatus: to.code,
                actorId: changedBy,
              ),
            );
          }));

  /// Kabul edilen sayısını artırır; son kontenjan dolduysa ilanı kapatır (FR-APP-07, POST-R6).
  static void _addAcceptance(TransactionScope transaction, Posting posting) {
    if (posting.remainingQuota == 0) {
      throw const ValidationFailure('Kontenjan dolu. Başvuru kabul edilemez.');
    }
    final closesPosting = posting.remainingQuota == 1 && posting.isPublished;
    transaction.update(FirestoreCollections.internshipPostings, posting.id, {
      'acceptedCount': posting.acceptedCount + 1,
      'updatedAt': FieldValue.serverTimestamp(),
      if (closesPosting) ...{
        'status': PostingStatus.closed.code,
        'closedReason': PostingClosedReason.quotaFull.code,
      },
    });
    if (closesPosting) {
      transaction.update(FirestoreCollections.companies, posting.companyId, {
        'activePostingCount': FieldValue.increment(-1), // POST-R3
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // ---------- 6.4 Geri çekme ----------

  @override
  Future<Result<void>> withdraw(Application application) => _guard(() async {
        // Transaction içinde sorgu yapılamadığı için planlanmış mülakatlar önce okunur.
        final interviewIds = await _remote.fetchScheduledInterviewIds(
          applicationId: application.id,
          studentId: application.studentId,
        );
        await _transactions.run((transaction) async {
          await _checkStatus(transaction, application);
          final ownerId = await _readCompanyOwnerId(transaction, application.companyId);

          _updateStatus(transaction, application, ApplicationStatus.withdrawn);
          _addHistory(
            transaction,
            application.id,
            from: application.status,
            to: ApplicationStatus.withdrawn,
            changedBy: application.studentId,
            changedByRole: AppRole.student,
          );
          for (final interviewId in interviewIds) {
            transaction.update(FirestoreCollections.interviews, interviewId, {
              'status': 'cancelled',
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
          _notifications.addToBatch(
            transaction,
            NotificationFactory.applicationWithdrawn(
              companyOwnerId: ownerId,
              applicationId: application.id,
              studentName: application.studentName,
              postingTitle: application.postingTitle,
              actorId: application.studentId,
            ),
          );
        });
      });

  // ---------- Ortak parçalar ----------

  /// Ekrandaki durum eskimiş olabilir (ör. öğrenci bu arada geri çekti); öyleyse işlem yapılmaz.
  static Future<void> _checkStatus(TransactionScope transaction, Application application) async {
    final data = await transaction.get(FirestoreCollections.applications, application.id);
    if (data?['status'] != application.status.code) {
      throw const ValidationFailure('Başvurunun durumu bu arada değişmiş. Güncel duruma göre tekrar deneyin.');
    }
  }

  static void _updateStatus(TransactionScope transaction, Application application, ApplicationStatus to) =>
      transaction.update(FirestoreCollections.applications, application.id, {
        'status': to.code,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  /// Her durum değişikliği geçmişe yazılır (FR-APP-08, DB-04).
  static void _addHistory(
    TransactionScope transaction,
    String applicationId, {
    required ApplicationStatus? from,
    required ApplicationStatus to,
    required String changedBy,
    required AppRole changedByRole,
    String? note,
  }) =>
      transaction.set(
        ApplicationRemoteDataSource.historyPathOf(applicationId),
        null,
        statusHistoryToFirestore(
            from: from, to: to, changedBy: changedBy, changedByRole: changedByRole, note: note),
      );

  static Future<Posting> _readPosting(TransactionScope transaction, String postingId) async {
    final data = await transaction.get(FirestoreCollections.internshipPostings, postingId);
    if (data == null) throw const NotFoundFailure('İlan bulunamadı.');
    return postingFromFirestore(postingId, data);
  }

  /// Bildirimin gideceği kişi.
  static Future<String> _readCompanyOwnerId(TransactionScope transaction, String companyId) async {
    final data = await transaction.get(FirestoreCollections.companies, companyId);
    if (data == null) throw const NotFoundFailure('Şirket bulunamadı.');
    return data['ownerId'] as String;
  }

  static List<Application> _toEntities(List<ApplicationDocument> docs) =>
      [for (final doc in docs) applicationFromFirestore(doc.id, doc.data)];

  static void _throwFailure(Object error) => throw FirebaseErrorMapper.map(error);

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }
}
