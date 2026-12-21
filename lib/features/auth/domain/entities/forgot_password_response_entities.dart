import 'package:equatable/equatable.dart';

class ForgotPasswordResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final ForgotPasswordResponseDataEntities? data;

  const ForgotPasswordResponseEntities({this.success, this.message, this.data});
  @override
  List<Object?> get props => [success, message, data];
}

class ForgotPasswordResponseDataEntities extends Equatable {
  final dynamic email;

  const ForgotPasswordResponseDataEntities({this.email});
  @override
  List<Object?> get props => [email];
}
