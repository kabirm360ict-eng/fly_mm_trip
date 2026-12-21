import 'package:equatable/equatable.dart';

class CreateTravelerResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;

  const CreateTravelerResponseEntities({this.success, this.message});

  @override
  List<Object?> get props => [success, message];
}
