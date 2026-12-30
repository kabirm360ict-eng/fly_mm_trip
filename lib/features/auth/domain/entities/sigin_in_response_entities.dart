import 'package:equatable/equatable.dart';

class SignInResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final SignInResponseDataEntities? data;
  final dynamic token;
  final dynamic accessToken;
  final dynamic refreshToken;
  final int? expiresIn;

  const SignInResponseEntities({
    this.success,
    this.message,
    this.data,
    this.token,
    this.accessToken,
    this.refreshToken,
    this.expiresIn,
  });

  @override
  List<Object?> get props => [
    success,
    message,
    data,
    token,
    accessToken,
    refreshToken,
    expiresIn,
  ];
}

class SignInResponseDataEntities extends Equatable {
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
  final dynamic password;

  const SignInResponseDataEntities({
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
    this.password,
  });

  @override
  List<Object?> get props => [
    username,
    firstName,
    lastName,
    gender,
    email,
    phoneNumber,
    photo,
    isVerified,
    status,
    createdAt,
    id,
    password,
  ];
}
