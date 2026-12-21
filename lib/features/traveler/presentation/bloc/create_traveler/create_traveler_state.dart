import 'package:equatable/equatable.dart';
import '../../../domain/entities/create_traveler_response_entities.dart';

abstract class CreateTravelerState extends Equatable {
  const CreateTravelerState();

  @override
  List<Object> get props => [];
}

class CreateTravelerInitialState extends CreateTravelerState {}

class CreateTravelerLoadingState extends CreateTravelerState {}

class CreateTravelerSuccessState extends CreateTravelerState {
  final CreateTravelerResponseEntities createTravelerResponseEntities;

  const CreateTravelerSuccessState({required this.createTravelerResponseEntities});

  @override
  List<Object> get props => [createTravelerResponseEntities];
}

class CreateTravelerFailureState extends CreateTravelerState {
  final String message;

  const CreateTravelerFailureState({required this.message});

  @override
  List<Object> get props => [message];
}
