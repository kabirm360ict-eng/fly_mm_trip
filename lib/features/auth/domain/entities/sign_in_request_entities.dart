import 'package:equatable/equatable.dart';

class SignInRequestEntities extends Equatable {
  final dynamic email;
  final dynamic password;
  final String? captchaToken;

  const SignInRequestEntities({this.email, this.password, this.captchaToken});

  @override
  List<Object?> get props => [email, password, captchaToken];
}
