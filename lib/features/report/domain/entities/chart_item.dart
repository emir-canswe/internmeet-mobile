import 'package:equatable/equatable.dart';

/// Grafikteki tek bir çubuk ya da dilim.
class ChartItem extends Equatable {
  const ChartItem(this.label, this.value);

  final String label;
  final int value;

  @override
  List<Object?> get props => [label, value];
}
