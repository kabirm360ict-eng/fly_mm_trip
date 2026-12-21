part of 'flight_booking_bloc.dart';

abstract class FlightBookingState extends Equatable {
  const FlightBookingState();

  @override
  List<Object> get props => [];
}

class FlightBookingInitial extends FlightBookingState {}

class FlightBookingLoadingState extends FlightBookingState {}

class FlightBookingSuccessState extends FlightBookingState {
  final FlightBookingResponseEntity flightBookingEntities;

  const FlightBookingSuccessState(this.flightBookingEntities);

  @override
  List<Object> get props => [flightBookingEntities];
}

class FlightBookingFailureState extends FlightBookingState {
  final String message;
  final FlightBookingResponseEntity? response;

  const FlightBookingFailureState(this.message, {this.response});

  @override
  List<Object> get props => [message, ?response];
}
