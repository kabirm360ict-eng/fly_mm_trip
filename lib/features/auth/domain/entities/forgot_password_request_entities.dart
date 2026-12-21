import 'package:equatable/equatable.dart';

class ForgotPasswordRequestEntities extends Equatable {
  final String? type; // reset_user
  final String? email;

  const ForgotPasswordRequestEntities({this.type, this.email});

  @override
  List<Object?> get props => [type, email];
}
