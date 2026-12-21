import 'package:equatable/equatable.dart';
import '../../../domain/entities/flight_revalidate_entities.dart';

abstract class FlightRevalidateState extends Equatable {
  const FlightRevalidateState();

  @override
  List<Object?> get props => [];
}

class FlightRevalidateInitialState extends FlightRevalidateState {}

class FlightRevalidateLoadingState extends FlightRevalidateState {}

class FlightRevalidateSuccessState extends FlightRevalidateState {
  final FlightRevalidateEntities flightRevalidateResponse;

  const FlightRevalidateSuccessState({required this.flightRevalidateResponse});

  @override
  List<Object?> get props => [flightRevalidateResponse];
}

class FlightRevalidateFailureState extends FlightRevalidateState {
  final String message;

  const FlightRevalidateFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
