import 'package:equatable/equatable.dart';

class HotelRoomFormHelper extends Equatable {
  final int adults;
  final int children;
  final int infants;
  final List<int?> childAges;

  const HotelRoomFormHelper({
    required this.adults,
    required this.children,
    required this.infants,
    this.childAges = const [],
  });

  @override
  List<Object?> get props => [adults, children, infants, childAges];
}
