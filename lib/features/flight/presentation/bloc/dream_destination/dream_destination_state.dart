part of 'dream_destination_bloc.dart';

abstract class DreamDestinationState extends Equatable {
  const DreamDestinationState();

  @override
  List<Object?> get props => [];
}

class DreamDestinationInitial extends DreamDestinationState {}

class DreamDestinationLoadingState extends DreamDestinationState {}

class DreamDestinationSuccessState extends DreamDestinationState {
  final DreamDestinationEntities dreamDestinationEntities;

  const DreamDestinationSuccessState({required this.dreamDestinationEntities});

  @override
  List<Object?> get props => [dreamDestinationEntities];
}

class DreamDestinationFailureState extends DreamDestinationState {
  final String message;

  const DreamDestinationFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
