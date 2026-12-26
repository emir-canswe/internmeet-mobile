import 'package:equatable/equatable.dart';

import '../../../system_data/domain/entities/lookup_item.dart';
import 'internship_type.dart';
import 'work_mode.dart';

/// İlan listesindeki arama ve filtreler (FR-SRCH-02, FR-SRCH-03). Boş alan "hepsi" demektir.
class PostingFilter extends Equatable {
  const PostingFilter({this.keyword = '', this.city, this.sector, this.workMode, this.internshipType});

  final String keyword;
  final City? city;
  final Sector? sector;
  final WorkMode? workMode;
  final InternshipType? internshipType;

  /// Arama kelimesi hariç seçili filtre sayısı (filtre butonundaki rozet).
  int get activeCount => [city, sector, workMode, internshipType].nonNulls.length;

  bool get isEmpty => keyword.isEmpty && activeCount == 0;

  PostingFilter withKeyword(String keyword) => PostingFilter(
        keyword: keyword.trim(),
        city: city,
        sector: sector,
        workMode: workMode,
        internshipType: internshipType,
      );

  /// Verilen seçimi kaldırır (ör. etiketteki çarpıya basınca).
  PostingFilter without(Object value) => PostingFilter(
        keyword: keyword == value ? '' : keyword,
        city: city == value ? null : city,
        sector: sector == value ? null : sector,
        workMode: workMode == value ? null : workMode,
        internshipType: internshipType == value ? null : internshipType,
      );

  @override
  List<Object?> get props => [keyword, city, sector, workMode, internshipType];
}
