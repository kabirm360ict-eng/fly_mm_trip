part of 'airport_bloc.dart';

sealed class AirportState extends Equatable {
  const AirportState();

  @override
  List<Object> get props => [];
}

final class AirportInitial extends AirportState {}

final class AirportLoadingState extends AirportState {}

final class AirportSuccessState extends AirportState {
  final AirportResponseEntities airportResponseEntities;

  const AirportSuccessState({required this.airportResponseEntities});

  @override
  List<Object> get props => [airportResponseEntities];
}

final class AirportFailureState extends AirportState {
  final String message;

  const AirportFailureState({required this.message});

  @override
  List<Object> get props => [message];
}
