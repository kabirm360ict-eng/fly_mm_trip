import 'package:equatable/equatable.dart';

class SignInRequestEntities extends Equatable {
  final dynamic email;
  final dynamic password;

  const SignInRequestEntities({this.email, this.password});

  @override
  List<Object?> get props => [email, password];
}
