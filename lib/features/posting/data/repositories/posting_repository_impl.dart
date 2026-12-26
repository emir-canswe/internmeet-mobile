import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_role.dart';
import '../../../../core/constants/firestore_collections.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/firebase_error_mapper.dart';
import '../../../../core/utils/batch_writer.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/utils/search_keyword_builder.dart';
import '../../../company/domain/entities/company.dart';
import '../../../notification/domain/entities/notification_factory.dart';
import '../../../notification/domain/repositories/notification_writer.dart';
import '../../../user_management/domain/entities/audit_action.dart';
import '../../../user_management/domain/entities/audit_log.dart';
import '../../../user_management/domain/repositories/audit_log_repository.dart';
import '../../domain/entities/posting.dart';
import '../../domain/entities/posting_filter.dart';
import '../../domain/entities/posting_info.dart';
import '../../domain/entities/posting_page.dart';
import '../../domain/entities/posting_status.dart';
import '../../domain/repositories/posting_repository.dart';
import '../datasources/posting_remote_data_source.dart';
import '../models/posting_model.dart';

/// İlan iş kuralları – docs/modules/internship-posting.md §6.
class PostingRepositoryImpl implements PostingRepository {
  const PostingRepositoryImpl(this._remote, this._notifications, this._auditLogs, this._newBatch);

  final PostingRemoteDataSource _remote;
  final NotificationWriter _notifications;
  final AuditLogRepository _auditLogs;

  /// Her işlem için yeni bir [BatchWriter] üretir.
  final BatchWriter Function() _newBatch;

  static const pageSize = 20;

  /// Firestore tek sorguda her koşulu karşılayamaz: staj türü, ikinci arama kelimesi ve son tarih burada
  /// elenir. Elenenler yüzünden sayfa eksik kalmasın diye sayfa dolana ya da ilan bitene kadar okunur.
  @override
  Future<Result<PostingPage>> getPublished(PostingFilter filter, {Object? cursor}) => _guard(() async {
        final now = DateTime.now();
        final words = SearchKeywordBuilder.wordsOf(filter.keyword);
        if (filter.keyword.isNotEmpty && words.isEmpty) return const PostingPage([]); // ör. yalnızca "?!"

        bool matches(Posting posting) {
          final keywords = SearchKeywordBuilder.build(posting.info.title, posting.companyName);
          return !posting.isExpiredAt(now) &&
              (filter.internshipType == null || posting.info.internshipType == filter.internshipType) &&
              words.every(keywords.contains);
        }

        final found = <Posting>[];
        Object? next = cursor;
        do {
          final page = await _remote.fetchPublished(
            keyword: words.firstOrNull,
            cityId: filter.city?.id,
            sectorId: filter.sector?.id,
            workMode: filter.workMode?.code,
            cursor: next,
            limit: pageSize,
          );
          found.addAll(page.documents.map(_toEntity).where(matches));
          next = page.cursor;
        } while (next != null && found.length < pageSize);
        return PostingPage(found, nextCursor: next);
      });

  @override
  Future<Result<Posting>> getById(String postingId) => _guard(() => _fetch(postingId));

  @override
  Future<Result<List<Posting>>> getPublishedOfCompany(String companyId) => _guard(() async {
        final postings = (await _remote.fetchPublishedOfCompany(companyId))
            .map(_toEntity)
            .where((posting) => !posting.isExpired)
            .toList();
        final oldest = DateTime(2000);
        return postings..sort((a, b) => (b.publishedAt ?? oldest).compareTo(a.publishedAt ?? oldest));
      });

  @override
  Stream<List<Posting>> watchOfCompany(String companyId) => _remote
      .watchOfCompany(companyId)
      .map((docs) => docs.map(_toEntity).toList())
      .handleError((Object error) => throw FirebaseErrorMapper.map(error));

  @override
  Future<Result<void>> create(
    PostingInfo info, {
    required Company company,
    required String createdBy,
    required bool publish,
  }) =>
      _guard(() async {
        final batch = _newBatch()
          ..set(FirestoreCollections.internshipPostings, null, {
            ...postingInfoToFirestore(info, companyName: company.info.name),
            'companyId': company.id,
            'companyName': company.info.name,
            'createdBy': createdBy,
            'acceptedCount': 0,
            'applicationCount': 0,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
            if (publish) ..._published else 'status': PostingStatus.draft.code,
          });
        if (publish) _changePostingCount(batch, company.id, 1);
        await batch.commit();
      });

  @override
  Future<Result<void>> update(Posting posting, PostingInfo info, {required bool publish}) => _guard(() async {
        if (publish) await _checkStatus(posting);
        final batch = _newBatch()
          ..update(FirestoreCollections.internshipPostings, posting.id, {
            ...postingInfoToFirestore(info, companyName: posting.companyName),
            'updatedAt': FieldValue.serverTimestamp(),
            if (publish) ..._published,
          });
        if (publish) _changePostingCount(batch, posting.companyId, 1);
        await batch.commit();
      });

  @override
  Future<Result<void>> publish(Posting posting) => _changeStatus(posting, _published, countChange: 1);

  @override
  Future<Result<void>> close(Posting posting) =>
      _changeStatus(posting, _closed(PostingClosedReason.byCompany), countChange: -1);

  @override
  Future<Result<void>> delete(Posting posting) => _guard(() async {
        final current = await _checkStatus(posting);
        if (!current.canBeDeleted) {
          throw const ValidationFailure('Bu ilana başvuru yapılmış; silinemez, yalnızca kapatılabilir.');
        }
        final batch = _newBatch()..delete(FirestoreCollections.internshipPostings, posting.id);
        if (current.isPublished) _changePostingCount(batch, posting.companyId, -1);
        await batch.commit();
      });

  @override
  Future<Result<void>> removeByCareerCenter(
    Posting posting, {
    required String actorId,
    required AppRole actorRole,
  }) =>
      _changeStatus(
        posting,
        _closed(PostingClosedReason.byCareerCenter),
        countChange: -1,
        extraWrites: (batch) {
          // NOT-R6. Şirketin tek yetkilisi olduğu için ilanı oluşturan kişi şirketin sahibidir.
          _notifications.addToBatch(
            batch,
            NotificationFactory.postingRemoved(
              companyOwnerId: posting.createdBy,
              postingId: posting.id,
              postingTitle: posting.info.title,
              actorId: actorId,
            ),
          );
          _auditLogs.addToBatch(
            batch,
            AuditLog(
              actorId: actorId,
              actorRole: actorRole,
              action: AuditAction.postingRemoved,
              targetId: posting.id,
              details: {'postingTitle': posting.info.title, 'companyName': posting.companyName},
            ),
          );
        },
      );

  /// POST-R3: ilanın durumu ile şirketin yayındaki ilan sayısı aynı anda değişir.
  Future<Result<void>> _changeStatus(
    Posting posting,
    Map<String, Object?> status, {
    required int countChange,
    void Function(BatchWriter batch)? extraWrites,
  }) =>
      _guard(() async {
        await _checkStatus(posting);
        final batch = _newBatch()
          ..update(FirestoreCollections.internshipPostings, posting.id, {
            ...status,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        _changePostingCount(batch, posting.companyId, countChange);
        extraWrites?.call(batch);
        await batch.commit();
      });

  /// Ekrandaki ilan eskimiş olabilir (ör. kariyer merkezi bu arada kaldırdı). Durum değiştiyse işlem
  /// yapılmaz; yoksa yayındaki ilan sayısı iki kez değişirdi.
  Future<Posting> _checkStatus(Posting posting) async {
    final current = await _fetch(posting.id);
    if (current.status != posting.status) {
      throw const ValidationFailure('İlanın durumu bu arada değişmiş. Sayfayı yenileyip tekrar deneyin.');
    }
    return current;
  }

  static Map<String, Object?> get _published => {
        'status': PostingStatus.published.code,
        'closedReason': null,
        'publishedAt': FieldValue.serverTimestamp(),
      };

  static Map<String, Object?> _closed(PostingClosedReason reason) => {
        'status': PostingStatus.closed.code,
        'closedReason': reason.code,
      };

  static void _changePostingCount(BatchWriter batch, String companyId, int change) =>
      batch.update(FirestoreCollections.companies, companyId, {
        'activePostingCount': FieldValue.increment(change),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  Future<Posting> _fetch(String postingId) async => _toEntity(await _remote.fetchById(postingId));

  static Posting _toEntity(PostingDocument doc) => postingFromFirestore(doc.id, doc.data);

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (e) {
      return Error(FirebaseErrorMapper.map(e));
    }
  }
}
