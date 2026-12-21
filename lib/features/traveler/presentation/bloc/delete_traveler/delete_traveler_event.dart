import 'package:equatable/equatable.dart';

abstract class DeleteTravelerEvent extends Equatable {
  const DeleteTravelerEvent();

  @override
  List<Object?> get props => [];
}

class SubmitDeleteTravelerEvent extends DeleteTravelerEvent {
  final dynamic id;

  const SubmitDeleteTravelerEvent({required this.id});

  @override
  List<Object?> get props => [id];
}
