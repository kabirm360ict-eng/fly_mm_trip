import 'package:equatable/equatable.dart';
import '../../../domain/entities/hotel_rooms_response_entitites.dart';

abstract class HotelRoomsState extends Equatable {
  const HotelRoomsState();

  @override
  List<Object?> get props => [];
}

class HotelRoomsInitialState extends HotelRoomsState {}

class HotelRoomsLoadingState extends HotelRoomsState {}

class HotelRoomsSuccessState extends HotelRoomsState {
  final HotelRoomsResponseEntities response;

  const HotelRoomsSuccessState(this.response);

  @override
  List<Object?> get props => [response];
}

class HotelRoomsFailureState extends HotelRoomsState {
  final String message;

  const HotelRoomsFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
