import 'package:equatable/equatable.dart';

class HotelRoomsRequestEntities extends Equatable {
  final dynamic hcode;
  final dynamic searchId;

  const HotelRoomsRequestEntities({this.hcode, this.searchId});

  @override
  List<Object?> get props => [hcode, searchId];
}
