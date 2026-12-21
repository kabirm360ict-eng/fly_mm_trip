import 'package:equatable/equatable.dart';
import '../../../domain/entities/create_traveler_request_entities.dart';

abstract class CreateTravelerEvent extends Equatable {
  const CreateTravelerEvent();

  @override
  List<Object> get props => [];
}

class SubmitCreateTravelerEvent extends CreateTravelerEvent {
  final List<CreateTravelerRequestEntities> requests;

  const SubmitCreateTravelerEvent({required this.requests});

  @override
  List<Object> get props => [requests];
}
