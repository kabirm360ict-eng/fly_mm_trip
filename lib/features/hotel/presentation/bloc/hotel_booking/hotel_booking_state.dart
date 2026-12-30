import 'package:equatable/equatable.dart';

import '../../../domain/entities/hotel_booking_response_entities.dart';

abstract class HotelBookingState extends Equatable {
  const HotelBookingState();

  @override
  List<Object?> get props => [];
}

class HotelBookingInitialState extends HotelBookingState {}

class HotelBookingLoadingState extends HotelBookingState {}

class HotelBookingSuccessState extends HotelBookingState {
  final HotelBookingResponseEntities response;

  const HotelBookingSuccessState(this.response);

  @override
  List<Object?> get props => [response];
}

class HotelBookingFailureState extends HotelBookingState {
  final String message;

  const HotelBookingFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
