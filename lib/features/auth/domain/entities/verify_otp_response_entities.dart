import 'package:equatable/equatable.dart';

class VerifyOtpResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final VerifyOtpResponseDataEntities? data;
  final dynamic token;

  const VerifyOtpResponseEntities({
    this.success,
    this.message,
    this.data,
    this.token,
  });

  @override
  List<Object?> get props => [success, message, data, token];
}

class VerifyOtpResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic username;
  final dynamic firstName;
  final dynamic lastName;
  final dynamic gender;
  final dynamic email;
  final dynamic phoneNumber;
  final bool? isVerified;
  final bool? status;
  final DateTime? createDate;

  const VerifyOtpResponseDataEntities({
    this.id,
    this.username,
    this.firstName,
    this.lastName,
    this.gender,
    this.email,
    this.phoneNumber,
    this.isVerified,
    this.status,
    this.createDate,
  });

  @override
  List<Object?> get props => [
    id,
    username,
    firstName,
    lastName,
    gender,
    email,
    phoneNumber,
    isVerified,
    status,
    createDate,
  ];
}
