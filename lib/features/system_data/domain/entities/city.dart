part of 'lookup_item.dart';

/// 81 il; admin değiştiremez (SYS-R5), bu yüzden hep aktiftir.
class City extends LookupItem {
  const City({required super.id, required super.name, required this.plateCode});

  final int plateCode;

  @override
  List<Object?> get props => [...super.props, plateCode];
}
