import 'package:equatable/equatable.dart';

class ChangePasswordResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;

  const ChangePasswordResponseEntities({this.success, this.message});

  @override
  List<Object?> get props => [success, message];
}
