part of 'lookup_item.dart';

class University extends LookupItem {
  const University({required super.id, required super.name, super.isActive, required this.cityId});

  final String cityId;

  @override
  List<Object?> get props => [...super.props, cityId];
}
