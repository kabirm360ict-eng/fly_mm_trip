import 'package:equatable/equatable.dart';
import '../../../domain/entities/update_traveler_response_entities.dart';

abstract class UpdateTravelerState extends Equatable {
  const UpdateTravelerState();

  @override
  List<Object> get props => [];
}

class UpdateTravelerInitialState extends UpdateTravelerState {}

class UpdateTravelerLoadingState extends UpdateTravelerState {}

class UpdateTravelerSuccessState extends UpdateTravelerState {
  final UpdateTravelerResponseEntities updateTravelerResponseEntities;

  const UpdateTravelerSuccessState({required this.updateTravelerResponseEntities});

  @override
  List<Object> get props => [updateTravelerResponseEntities];
}

class UpdateTravelerFailureState extends UpdateTravelerState {
  final String message;

  const UpdateTravelerFailureState({required this.message});

  @override
  List<Object> get props => [message];
}
