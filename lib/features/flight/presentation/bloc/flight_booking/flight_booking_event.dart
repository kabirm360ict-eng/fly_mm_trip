part of 'flight_booking_bloc.dart';


abstract class FlightBookingEvent extends Equatable {
  const FlightBookingEvent();

  @override
  List<Object> get props => [];
}

class SubmitFlightBookingEvent extends FlightBookingEvent {
  final FlightBookingParams params;

  const SubmitFlightBookingEvent({required this.params});

  @override
  List<Object> get props => [params];
}
