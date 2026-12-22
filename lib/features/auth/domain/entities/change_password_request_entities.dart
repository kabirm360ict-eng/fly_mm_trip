import 'package:equatable/equatable.dart';

class ChangePasswordRequestEntities extends Equatable {
  final dynamic email;
  final dynamic password;
  final dynamic token;
  final String? captchaToken;

  const ChangePasswordRequestEntities({this.email, this.password, this.token, this.captchaToken});

  @override
  List<Object?> get props => [email, password, token, captchaToken];
}
