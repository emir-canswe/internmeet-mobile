import 'package:equatable/equatable.dart';

import 'posting.dart';

/// Öğrencinin kaydettiği ilanın özeti – docs/04 §3.16. İlan kapansa da listede kalabilsin diye
/// başlık, şirket, şehir ve tarih kopyalanır.
class SavedPosting extends Equatable {
  const SavedPosting({
    required this.postingId,
    required this.title,
    required this.companyName,
    required this.cityName,
    required this.deadline,
  });

  SavedPosting.of(Posting posting)
      : this(
          postingId: posting.id,
          title: posting.info.title,
          companyName: posting.companyName,
          cityName: posting.info.cityName,
          deadline: posting.info.deadline,
        );

  final String postingId;
  final String title;
  final String companyName;
  final String cityName;
  final DateTime deadline;

  bool get isExpired => !deadline.isAfter(DateTime.now());

  @override
  List<Object?> get props => [postingId, title, companyName, cityName, deadline];
}
