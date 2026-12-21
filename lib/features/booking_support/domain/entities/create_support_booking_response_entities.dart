import 'package:equatable/equatable.dart';

class CreateSupportBookingResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final CreateSupportBookingResponseDataEntities? data;

  const CreateSupportBookingResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class CreateSupportBookingResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic attachmentsJson;

  const CreateSupportBookingResponseDataEntities({this.id, this.attachmentsJson});

  @override
  List<Object?> get props => [id, attachmentsJson];
}