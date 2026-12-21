part of 'cancel_booking_bloc.dart';

abstract class CancelBookingEvent extends Equatable {
  const CancelBookingEvent();

  @override
  List<Object> get props => [];
}

class SubmitCancelBookingEvent extends CancelBookingEvent {
  final dynamic id;

  const SubmitCancelBookingEvent({this.id});

  @override
  List<Object> get props => [id];
}
