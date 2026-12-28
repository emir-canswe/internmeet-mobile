import '../../../../core/constants/app_role.dart';
import '../../../../core/utils/list_page.dart';
import '../../../../core/utils/result.dart';
import '../../../company/domain/entities/company.dart';
import '../entities/posting.dart';
import '../entities/posting_filter.dart';
import '../entities/posting_info.dart';

abstract interface class PostingRepository {
  /// Yayındaki ilanlar, en yeni üstte. Süresi dolanlar listeye girmez (POST-R7).
  Future<Result<ListPage<Posting>>> getPublished(PostingFilter filter, {Object? cursor});

  Future<Result<Posting>> getById(String postingId);

  /// Şirketin yayındaki ilanları; şirketin herkese açık sayfası için.
  Future<Result<List<Posting>>> getPublishedOfCompany(String companyId);

  /// Şirketin bütün ilanları (taslak ve kapalılar dahil), canlı.
  Stream<List<Posting>> watchOfCompany(String companyId);

  /// Yeni ilan; [publish] false ise taslak olur (POST-R1).
  Future<Result<void>> create(PostingInfo info,
      {required Company company, required String createdBy, required bool publish});

  /// [publish] true ise bilgiler kaydedilirken ilan yayına da alınır.
  Future<Result<void>> update(Posting posting, PostingInfo info, {required bool publish});

  /// Durum ve şirketin yayındaki ilan sayısı birlikte değişir (POST-R3).
  Future<Result<void>> publish(Posting posting);
  Future<Result<void>> close(Posting posting);

  Future<Result<void>> delete(Posting posting);

  /// Kariyer merkezi kaldırır: ilan + sayaç + bildirim + işlem kaydı birlikte yazılır (POST-R10).
  Future<Result<void>> removeByCareerCenter(Posting posting, {required String actorId, required AppRole actorRole});
}
