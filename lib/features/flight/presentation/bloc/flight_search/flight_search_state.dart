part of 'flight_search_bloc.dart';

sealed class FlightSearchState extends Equatable {
  const FlightSearchState();

  @override
  List<Object> get props => [];
}

final class FlightSearchInitial extends FlightSearchState {}

final class FlightSearchLoadingState extends FlightSearchState {}

final class FlightSearchSuccessState extends FlightSearchState {
  final List<FlightSearchSseResponseEntities> flightSearchResponse;

  const FlightSearchSuccessState({required this.flightSearchResponse});

  @override
  List<Object> get props => [flightSearchResponse];
}

final class FlightSearchFailureState extends FlightSearchState {
  final String message;

  const FlightSearchFailureState({required this.message});

  @override
  List<Object> get props => [message];
}
