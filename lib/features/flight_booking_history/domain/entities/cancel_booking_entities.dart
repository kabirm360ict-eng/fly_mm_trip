import 'package:equatable/equatable.dart';

class CancelBookingEntities extends Equatable {
  final bool? success;
  final dynamic message;

  const CancelBookingEntities({this.success, this.message});

  @override
  List<Object?> get props => [success, message];
}