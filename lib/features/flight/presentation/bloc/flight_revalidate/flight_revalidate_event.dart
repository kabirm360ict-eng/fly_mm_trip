import 'package:equatable/equatable.dart';

abstract class FlightRevalidateEvent extends Equatable {
  const FlightRevalidateEvent();

  @override
  List<Object?> get props => [];
}

class FetchFlightRevalidateEvent extends FlightRevalidateEvent {
  final String searchId;
  final String flightId;

  const FetchFlightRevalidateEvent({
    required this.searchId,
    required this.flightId,
  });

  @override
  List<Object?> get props => [searchId, flightId];
}
