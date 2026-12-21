part of 'flight_booking_list_bloc.dart';

abstract class FlightBookingListEvent extends Equatable {
  const FlightBookingListEvent();

  @override
  List<Object?> get props => [];
}

class FetchFlightBookingListEvent extends FlightBookingListEvent {
  final int skip;
  final int limit;
  final String? status;

  const FetchFlightBookingListEvent({this.skip = 0, this.limit = 200, this.status});

  @override
  List<Object?> get props => [skip, limit, status];
}
