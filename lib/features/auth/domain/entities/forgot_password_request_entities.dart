import 'package:equatable/equatable.dart';

class ForgotPasswordRequestEntities extends Equatable {
  final String? type; // reset_user
  final String? email;
  final String? captchaToken;

  const ForgotPasswordRequestEntities({this.type, this.email, this.captchaToken});

  @override
  List<Object?> get props => [type, email, captchaToken];
}
