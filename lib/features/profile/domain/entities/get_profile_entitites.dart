import 'package:equatable/equatable.dart';

class GetProfileResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final GetProfileResponseDataEntities? data;

  const GetProfileResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class GetProfileResponseDataEntities extends Equatable {
  final dynamic username;
  final dynamic firstName;
  final dynamic lastName;
  final dynamic gender;
  final dynamic email;
  final dynamic phoneNumber;
  final dynamic photo;
  final bool? isVerified;
  final bool? status;
  final DateTime? createdAt;
  final dynamic id;

  const GetProfileResponseDataEntities({
    this.username,
    this.firstName,
    this.lastName,
    this.gender,
    this.email,
    this.phoneNumber,
    this.photo,
    this.isVerified,
    this.status,
    this.createdAt,
    this.id,
  });

  @override
  List<Object?> get props => [username, firstName, lastName, gender, email, phoneNumber, photo, isVerified, status, createdAt, id];
}