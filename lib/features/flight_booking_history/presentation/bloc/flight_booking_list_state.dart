part of 'flight_booking_list_bloc.dart';

abstract class FlightBookingListState extends Equatable {
  const FlightBookingListState();

  @override
  List<Object> get props => [];
}

class FlightBookingListInitial extends FlightBookingListState {}

class FlightBookingListLoadingState extends FlightBookingListState {}

class FlightBookingListSuccessState extends FlightBookingListState {
  final GetFlightBookingListEntities flightBookingListEntities;

  const FlightBookingListSuccessState(this.flightBookingListEntities);

  @override
  List<Object> get props => [flightBookingListEntities];
}

class FlightBookingListFailureState extends FlightBookingListState {
  final String message;

  const FlightBookingListFailureState(this.message);

  @override
  List<Object> get props => [message];
}
