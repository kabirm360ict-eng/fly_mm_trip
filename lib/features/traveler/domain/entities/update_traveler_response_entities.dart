import 'package:equatable/equatable.dart';

class UpdateTravelerResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;

  const UpdateTravelerResponseEntities({this.success, this.message});

  @override
  List<Object?> get props => [success, message];
}
