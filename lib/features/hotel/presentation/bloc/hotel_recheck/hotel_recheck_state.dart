import 'package:equatable/equatable.dart';
import '../../../domain/entities/hotel_recheck_response_entities.dart';

abstract class HotelRecheckState extends Equatable {
  const HotelRecheckState();

  @override
  List<Object?> get props => [];
}

class HotelRecheckInitialState extends HotelRecheckState {}

class HotelRecheckLoadingState extends HotelRecheckState {}

class HotelRecheckSuccessState extends HotelRecheckState {
  final HotelRecheckResponseEntities response;

  const HotelRecheckSuccessState(this.response);

  @override
  List<Object?> get props => [response];
}

class HotelRecheckFailureState extends HotelRecheckState {
  final String message;

  const HotelRecheckFailureState(this.message);

  @override
  List<Object?> get props => [message];
}
