part of 'flight_search_bloc.dart';

sealed class FlightSearchEvent extends Equatable {
  const FlightSearchEvent();

  @override
  List<Object?> get props => [];
}

class GetFlightSearchEvent extends FlightSearchEvent {
  final int tripType;
  final String fromCode;
  final String toCode;
  final DateTime departureDate;
  final DateTime? returnDate;
  final List<Map<String, dynamic>> multiCityLegs;
  final int adults;
  final int children;
  final int infants;
  final String seatClass;
  final List<int?>? childAges;
  final String? fareType;

  const GetFlightSearchEvent({
    required this.tripType,
    required this.fromCode,
    required this.toCode,
    required this.departureDate,
    this.returnDate,
    required this.multiCityLegs,
    required this.adults,
    required this.children,
    required this.infants,
    required this.seatClass,
    this.childAges,
    this.fareType,
  });

  @override
  List<Object?> get props => [
    tripType,
    fromCode,
    toCode,
    departureDate,
    returnDate,
    multiCityLegs,
    adults,
    children,
    infants,
    seatClass,
    childAges,
    fareType,
  ];
}
