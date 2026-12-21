import 'package:equatable/equatable.dart';
import '../../../domain/entities/update_traveler_request_entities.dart';

abstract class UpdateTravelerEvent extends Equatable {
  const UpdateTravelerEvent();

  @override
  List<Object> get props => [];
}

class SubmitUpdateTravelerEvent extends UpdateTravelerEvent {
  final dynamic id;
  final UpdateTravelerRequestEntities request;

  const SubmitUpdateTravelerEvent({required this.id, required this.request});

  @override
  List<Object> get props => [id, request];
}
