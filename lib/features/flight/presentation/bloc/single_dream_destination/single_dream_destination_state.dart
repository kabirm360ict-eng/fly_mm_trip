import 'package:equatable/equatable.dart';
import '../../../domain/entities/single_dream_destination_entities.dart';

abstract class SingleDreamDestinationState extends Equatable {
  const SingleDreamDestinationState();

  @override
  List<Object> get props => [];
}

class SingleDreamDestinationInitialState extends SingleDreamDestinationState {}

class SingleDreamDestinationLoadingState extends SingleDreamDestinationState {}

class SingleDreamDestinationSuccessState extends SingleDreamDestinationState {
  final SingleDreamDestinationEntities destination;

  const SingleDreamDestinationSuccessState({required this.destination});

  @override
  List<Object> get props => [destination];
}

class SingleDreamDestinationFailureState extends SingleDreamDestinationState {
  final String message;

  const SingleDreamDestinationFailureState({required this.message});

  @override
  List<Object> get props => [message];
}
