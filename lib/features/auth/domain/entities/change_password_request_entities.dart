import 'package:equatable/equatable.dart';

class ChangePasswordRequestEntities extends Equatable {
  final dynamic email;
  final dynamic password;
  final dynamic token;

  const ChangePasswordRequestEntities({this.email, this.password, this.token});

  @override
  List<Object?> get props => [email, password, token];
}
