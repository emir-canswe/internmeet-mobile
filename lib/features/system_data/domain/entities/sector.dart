part of 'lookup_item.dart';

class Sector extends LookupItem {
  const Sector({required super.id, required super.name, super.isActive, this.order = 0});

  /// Listeleme sırası; yeni sektör sona eklenir.
  final int order;

  @override
  List<Object?> get props => [...super.props, order];
}
