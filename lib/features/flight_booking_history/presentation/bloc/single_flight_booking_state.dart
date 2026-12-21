part of 'single_flight_booking_bloc.dart';

abstract class SingleFlightBookingState extends Equatable {
  const SingleFlightBookingState();

  @override
  List<Object> get props => [];
}

class SingleFlightBookingInitial extends SingleFlightBookingState {}

class SingleFlightBookingLoadingState extends SingleFlightBookingState {}

class SingleFlightBookingSuccessState extends SingleFlightBookingState {
  final GetSingleFlightBookingEntities singleFlightBookingEntities;

  const SingleFlightBookingSuccessState(this.singleFlightBookingEntities);

  @override
  List<Object> get props => [singleFlightBookingEntities];
}

class SingleFlightBookingFailureState extends SingleFlightBookingState {
  final String message;

  const SingleFlightBookingFailureState(this.message);

  @override
  List<Object> get props => [message];
}
