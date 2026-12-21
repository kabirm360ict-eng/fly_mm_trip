part of 'single_flight_booking_bloc.dart';

abstract class SingleFlightBookingEvent extends Equatable {
  const SingleFlightBookingEvent();

  @override
  List<Object> get props => [];
}

class FetchSingleFlightBookingEvent extends SingleFlightBookingEvent {
  final String id;

  const FetchSingleFlightBookingEvent(this.id);

  @override
  List<Object> get props => [id];
}
