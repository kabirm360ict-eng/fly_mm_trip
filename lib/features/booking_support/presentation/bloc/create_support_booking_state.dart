part of 'create_support_booking_bloc.dart';

sealed class CreateSupportBookingState extends Equatable {
  const CreateSupportBookingState();

  @override
  List<Object?> get props => [];
}

class CreateSupportBookingInitialState extends CreateSupportBookingState {}

class CreateSupportBookingLoadingState extends CreateSupportBookingState {}

class CreateSupportBookingSuccessState extends CreateSupportBookingState {
  final CreateSupportBookingResponseEntities responseEntities;

  const CreateSupportBookingSuccessState({required this.responseEntities});

  @override
  List<Object?> get props => [responseEntities];
}

class CreateSupportBookingFailureState extends CreateSupportBookingState {
  final dynamic message;

  const CreateSupportBookingFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
