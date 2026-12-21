import 'package:equatable/equatable.dart';

class CreateVisaApplicationResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic invoiceId;
  final dynamic invoiceNumber;

  const CreateVisaApplicationResponseEntities({this.success, this.message, this.invoiceId, this.invoiceNumber});

  @override
  List<Object?> get props => [success, message, invoiceId, invoiceNumber];
}
