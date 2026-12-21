import 'package:equatable/equatable.dart';

class ManualBankTransferResponseEntities extends Equatable {
  final bool? success;
  final String? message;
  final dynamic data;

  const ManualBankTransferResponseEntities({
    this.success,
    this.message,
    this.data,
  });

  @override
  List<Object?> get props => [success, message, data];
}
