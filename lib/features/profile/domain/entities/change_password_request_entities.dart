import 'package:equatable/equatable.dart';

class ChangePasswordRequestEntities extends Equatable {
  final dynamic oldPassword;
  final dynamic newPassword;

  const ChangePasswordRequestEntities({this.oldPassword, this.newPassword});

  @override
  List<Object?> get props => [oldPassword, newPassword];
}
