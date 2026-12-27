import 'package:equatable/equatable.dart';

/// Sonuçlanan başvuruların yüzde kaçı kabul edildi (REP-R1).
class AcceptanceRate extends Equatable {
  const AcceptanceRate({required this.accepted, required this.rejected});

  final int accepted;
  final int rejected;

  /// Sonuçlanan başvuru yoksa null.
  int? get percent {
    final decided = accepted + rejected;
    return decided == 0 ? null : (accepted * 100 / decided).round();
  }

  /// Ekranda görünen yazı: `%75` ya da `–`.
  String get label => percent == null ? '–' : '%$percent';

  @override
  List<Object?> get props => [accepted, rejected];
}
