import 'package:equatable/equatable.dart';

class HotelRecheckRequestEntities extends Equatable {
  final dynamic searchId;
  final dynamic nights;
  final List<RoomRecheckEntitites>? rooms;

  const HotelRecheckRequestEntities({this.searchId, this.nights, this.rooms});

  @override
  List<Object?> get props => [searchId, nights, rooms];
}

class RoomRecheckEntitites extends Equatable {
  final dynamic rateKey;
  final dynamic groupCode;

  const RoomRecheckEntitites({this.rateKey, this.groupCode});

  @override
  List<Object?> get props => [rateKey, groupCode];
}
