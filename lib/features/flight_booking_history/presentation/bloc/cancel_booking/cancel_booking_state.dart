part of 'cancel_booking_bloc.dart';

abstract class CancelBookingState extends Equatable {
  const CancelBookingState();

  @override
  List<Object> get props => [];
}

class CancelBookingInitial extends CancelBookingState {}

class CancelBookingLoadingState extends CancelBookingState {}

class CancelBookingSuccessState extends CancelBookingState {
  final CancelBookingEntities cancelBookingEntities;

  const CancelBookingSuccessState(this.cancelBookingEntities);

  @override
  List<Object> get props => [cancelBookingEntities];
}

class CancelBookingFailureState extends CancelBookingState {
  final String message;

  const CancelBookingFailureState(this.message);

  @override
  List<Object> get props => [message];
}
