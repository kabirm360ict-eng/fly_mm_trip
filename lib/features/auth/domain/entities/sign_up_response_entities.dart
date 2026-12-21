import 'package:equatable/equatable.dart';

class SignUpResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final SignUpResponseDataEntities? data;

  const SignUpResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class SignUpResponseDataEntities extends Equatable {
  final dynamic email;
  final PayloadEntities? payload;

  const SignUpResponseDataEntities({this.email, this.payload});

  @override
  List<Object?> get props => [email, payload];
}

class PayloadEntities extends Equatable {
  final dynamic firstName;
  final dynamic lastName;
  final dynamic gender;
  final dynamic email;
  final dynamic phoneNumber;
  final dynamic username;
  final dynamic password;

  const PayloadEntities({
    this.firstName,
    this.lastName,
    this.gender,
    this.email,
    this.phoneNumber,
    this.username,
    this.password,
  });

  @override
  List<Object?> get props => [
    firstName,
    lastName,
    gender,
    email,
    phoneNumber,
    username,
    password,
  ];
}
