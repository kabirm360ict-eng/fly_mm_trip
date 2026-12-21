part of 'hotel_location_bloc.dart';

sealed class HotelLocationState extends Equatable {
  const HotelLocationState();

  @override
  List<Object?> get props => [];
}

class HotelLocationInitialState extends HotelLocationState {}

class HotelLocationLoadingState extends HotelLocationState {}

class HotelLocationSuccessState extends HotelLocationState {
  final HotelLocationResponseEntities hotelLocationEntities;

  const HotelLocationSuccessState({required this.hotelLocationEntities});

  @override
  List<Object?> get props => [hotelLocationEntities];
}

class HotelLocationFailureState extends HotelLocationState {
  final dynamic message;

  const HotelLocationFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
