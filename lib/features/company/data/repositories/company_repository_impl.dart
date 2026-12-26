import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/batch_writer.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/search_keyword_builder.dart';
import '../../../notification/domain/entities/app_notification.dart';
import '../../../notification/domain/entities/notification_factory.dart';
import '../../../notification/domain/repositories/notification_writer.dart';
import '../../../user_management/domain/entities/audit_action.dart';
import '../../../user_management/domain/entities/audit_log.dart';
import '../../../user_management/domain/repositories/audit_log_repository.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/company_info.dart';
import '../../domain/entities/company_review.dart';
import '../../domain/entities/company_status.dart';
import '../../domain/repositories/company_repository.dart';
import '../datasources/company_remote_data_source.dart';
import '../models/company_model.dart';

/// Şirket iş kuralları – docs/modules/company-management.md §6 (COMP-R1..R7).
class CompanyRepositoryImpl implements CompanyRepository {
  const CompanyRepositoryImpl(this._remote, this._notifications, this._auditLogs, this._newBatch);

  final CompanyRemoteDataSource _remote;
  final NotificationWriter _notifications;
  final AuditLogRepository _auditLogs;

  /// Her işlem için yeni bir [BatchWriter] üretir.
  final BatchWriter Function() _newBatch;

  @override
  Future<Result<void>> create({
    required String ownerId,
    required String memberTitle,
    required CompanyInfo info,
  }) =>
      _guard(() async {
        final batch = _newBatch();
        final companyId = batch.set(FirestoreCollections.companies, null, {
          ...companyInfoToFirestore(info),
          'status': CompanyStatus.pending.code,
          'ownerId': ownerId,
          'activePostingCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        batch
          ..set(
            FirestoreCollections.companyMembers,
            companyMemberId(companyId, ownerId),
            ownerMemberToFirestore(companyId: companyId, userId: ownerId, title: memberTitle),
          )
          ..update(FirestoreCollections.users, ownerId, {
            'companyId': companyId,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        await batch.commit();
      });

  @override
  Future<Result<void>> update(Company company, CompanyInfo info) => _guard(() async {
        final batch = _newBatch()
          ..update(FirestoreCollections.companies, company.id, {
            ...companyInfoToFirestore(info),
            if (company.isRejected) 'status': CompanyStatus.pending.code, // COMP-R6
            'updatedAt': FieldValue.serverTimestamp(),
          });
        await _updatePostingCopies(batch, company, info);
        await batch.commit();
      });

  /// COMP-R7: ilanlardaki kopyalar. Her ilanın kendi sektörü ve şehri olduğu için bunlar yalnızca
  /// şirketin eski değerini taşıyan ilanlarda değişir; bilerek başka şehirde açılan ilana dokunulmaz.
  Future<void> _updatePostingCopies(BatchWriter batch, Company company, CompanyInfo info) async {
    final old = company.info;
    final nameChanged = info.name != old.name;
    final sectorChanged = info.sectorId != old.sectorId;
    final cityChanged = info.cityId != old.cityId;
    if (!nameChanged && !sectorChanged && !cityChanged) return;

    for (final posting in await _remote.fetchPostings(company.id)) {
      final changes = {
        if (nameChanged) ...{
          'companyName': info.name.trim(),
          'searchKeywords': SearchKeywordBuilder.build(posting.data['title'] as String? ?? '', info.name), // POST-R4
        },
        if (sectorChanged && posting.data['sectorId'] == old.sectorId) ...{
          'sectorId': info.sectorId,
          'sectorName': info.sectorName,
        },
        if (cityChanged && posting.data['cityId'] == old.cityId) ...{
          'cityId': info.cityId,
          'cityName': info.cityName,
        },
      };
      if (changes.isEmpty) continue;
      batch.update(FirestoreCollections.internshipPostings, posting.id, {
        ...changes,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Stream<Company> watchById(String companyId) =>
      _remote.watchById(companyId).map((doc) => companyFromFirestore(doc.id, doc.data)).transform(_mapErrors());

  @override
  Future<Result<Company>> getById(String companyId) => _guard(() => _fetch(companyId));

  @override
  Stream<List<Company>> watchByStatus(CompanyStatus status, {required int limit}) => _remote
      .watchByStatus(status.code, limit: limit)
      .map((docs) => [for (final doc in docs) companyFromFirestore(doc.id, doc.data)])
      .transform(_mapErrors());

  @override
  Future<Result<void>> review(CompanyReview review) => _guard(() async {
        // Başka bir yetkili bu arada karar vermiş olabilir; ikinci kez karar ve bildirim yazılmaz.
        final company = await _fetch(review.company.id);
        if (company.status != CompanyStatus.pending) {
          throw const ValidationFailure('Bu şirket daha önce incelenmiş.');
        }

        final batch = _newBatch()
          ..update(FirestoreCollections.companies, company.id, {
            'status': review.newStatus.code,
            'rejectionReason': review.rejectionReason,
            'reviewedBy': review.reviewerId,
            'reviewedAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        _notifications.addToBatch(batch, _notificationOf(review, company));
        _auditLogs.addToBatch(
          batch,
          AuditLog(
            actorId: review.reviewerId,
            actorRole: review.reviewerRole,
            action: review.rejectionReason == null ? AuditAction.companyApproved : AuditAction.companyRejected,
            targetId: company.id,
            details: {'companyName': company.info.name, 'reason': ?review.rejectionReason},
          ),
        );
        await batch.commit();
      });

  /// NOT-R3
  static AppNotification _notificationOf(CompanyReview review, Company company) =>
      switch (review.rejectionReason) {
        null => NotificationFactory.companyApproved(
            companyOwnerId: company.ownerId,
            companyId: company.id,
            actorId: review.reviewerId,
          ),
        final reason => NotificationFactory.companyRejected(
            companyOwnerId: company.ownerId,
            companyId: company.id,
            reason: reason,
            actorId: review.reviewerId,
          ),
      };

  Future<Company> _fetch(String companyId) async {
    final doc = await _remote.fetchById(companyId);
    return companyFromFirestore(doc.id, doc.data);
  }

  static StreamTransformer<T, T> _mapErrors<T>() => StreamTransformer.fromHandlers(
        handleError: (error, _, sink) => sink.addError(FirebaseErrorMapper.map(error)),
      );

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }
}
