import 'package:equatable/equatable.dart';
import '../../../domain/entities/delete_traveler_entities.dart';

abstract class DeleteTravelerState extends Equatable {
  const DeleteTravelerState();

  @override
  List<Object?> get props => [];
}

class DeleteTravelerInitialState extends DeleteTravelerState {}

class DeleteTravelerLoadingState extends DeleteTravelerState {}

class DeleteTravelerSuccessState extends DeleteTravelerState {
  final DeleteTravelerEntities deleteTravelerEntities;

  const DeleteTravelerSuccessState({required this.deleteTravelerEntities});

  @override
  List<Object?> get props => [deleteTravelerEntities];
}

class DeleteTravelerFailureState extends DeleteTravelerState {
  final String message;

  const DeleteTravelerFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
