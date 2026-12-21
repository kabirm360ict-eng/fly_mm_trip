import 'package:equatable/equatable.dart';

class HotelSearchRequestEntities extends Equatable {
  final dynamic currency;
  final dynamic clientNationality;
  final dynamic destination;
  final dynamic code;
  final dynamic name;
  final List<RoomRequestEntities>? rooms;
  final dynamic checkin;
  final dynamic checkout;

  const HotelSearchRequestEntities({
    this.currency,
    this.clientNationality,
    this.destination,
    this.code,
    this.name,
    this.rooms,
    this.checkin,
    this.checkout,
  });

  @override
  List<Object?> get props => [currency, clientNationality, destination, code, name, rooms, checkin, checkout];
}

class RoomRequestEntities extends Equatable {
  final dynamic adults;
  final dynamic noOfInfants;
  final List<dynamic> childrenAges;

  const RoomRequestEntities({required this.adults, required this.noOfInfants, required this.childrenAges});

  @override
  List<Object?> get props => [adults, noOfInfants, childrenAges];
}
