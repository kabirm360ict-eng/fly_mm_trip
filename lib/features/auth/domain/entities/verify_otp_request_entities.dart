import 'package:equatable/equatable.dart';

class VerifyOtpRequestEntities extends Equatable {
  final dynamic email;
  final dynamic otp;
  final PayloadEntities? payload;

  const VerifyOtpRequestEntities({this.email, this.otp, this.payload});

  @override
  List<Object?> get props => [email, otp, payload];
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
