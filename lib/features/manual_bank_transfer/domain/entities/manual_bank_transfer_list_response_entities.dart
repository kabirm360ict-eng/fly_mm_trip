import 'package:equatable/equatable.dart';

class ManualBankTransferListResponseEntities extends Equatable {
  final bool? success;
  final dynamic total;
  final List<ManualBankTransferItemEntities>? data;

  const ManualBankTransferListResponseEntities({this.success, this.total, this.data});

  @override
  List<Object?> get props => [success, total, data];
}

class ManualBankTransferItemEntities extends Equatable {
  final dynamic id;
  final dynamic amount;
  final dynamic bankName;
  final dynamic transferDate;
  final dynamic invoiceCopy;
  final dynamic status;
  final dynamic createdAt;
  final dynamic invoiceId;
  final dynamic refType;
  final dynamic username;
  final dynamic firstName;
  final dynamic lastName;

  const ManualBankTransferItemEntities({
    this.id,
    this.amount,
    this.bankName,
    this.transferDate,
    this.invoiceCopy,
    this.status,
    this.createdAt,
    this.invoiceId,
    this.refType,
    this.username,
    this.firstName,
    this.lastName,
  });

  @override
  List<Object?> get props => [id, amount, bankName, transferDate, invoiceCopy, status, createdAt, invoiceId, refType, username, firstName, lastName];
}
