import 'package:equatable/equatable.dart';

class MatchOtpRequestEntities extends Equatable {
  final dynamic type; // reset_user
  final dynamic email;
  final dynamic otp;

  const MatchOtpRequestEntities({this.type, this.email, this.otp});

  @override
  List<Object?> get props => [type, email, otp];
}
