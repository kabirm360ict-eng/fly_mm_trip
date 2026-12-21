part of 'hotel_search_bloc.dart';

abstract class HotelSearchState extends Equatable {
  const HotelSearchState();

  @override
  List<Object?> get props => [];
}

class HotelSearchInitialState extends HotelSearchState {}

class HotelSearchLoadingState extends HotelSearchState {}

class HotelSearchSuccessState extends HotelSearchState {
  final HotelSearchResponseEntities response;

  const HotelSearchSuccessState(this.response);

  @override
  List<Object?> get props => [response];
}

class HotelSearchFailureState extends HotelSearchState {
  final dynamic message;

  const HotelSearchFailureState(this.message);

  @override
  List<Object?> get props => [message];
}