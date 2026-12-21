import 'package:equatable/equatable.dart';

class DeleteTravelerEntities extends Equatable {
  final bool? success;
  final dynamic message;

  const DeleteTravelerEntities({this.success, this.message});

  @override
  List<Object?> get props => [success, message];
}