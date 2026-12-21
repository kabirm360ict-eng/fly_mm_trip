import 'package:equatable/equatable.dart';

class UpdateProfileResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final UpdateProfileResponseDataEntities? data;

  const UpdateProfileResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class UpdateProfileResponseDataEntities extends Equatable {
  final dynamic username;
  final dynamic firstName;
  final dynamic lastName;
  final dynamic gender;
  final dynamic photo;

  const UpdateProfileResponseDataEntities({this.username, this.firstName, this.lastName, this.gender, this.photo});

  @override
  List<Object?> get props => [username, firstName, lastName, gender, photo];
}
