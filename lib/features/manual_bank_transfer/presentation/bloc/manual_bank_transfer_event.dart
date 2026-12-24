import 'package:equatable/equatable.dart';

abstract class ManualBankTransferEvent extends Equatable {
  const ManualBankTransferEvent();

  @override
  List<Object?> get props => [];
}

class SubmitManualBankTransferEvent extends ManualBankTransferEvent {
  final String invoiceId;
  final String amount;
  final String bankName;
  final String? accountNumber;
  final String? accountName;
  final String? transferDate;
  final String receiptFilePath;

  const SubmitManualBankTransferEvent({
    required this.invoiceId,
    required this.amount,
    required this.bankName,
    this.accountNumber,
    this.accountName,
    this.transferDate,
    required this.receiptFilePath,
  });

  @override
  List<Object?> get props => [
        invoiceId,
        amount,
        bankName,
        accountNumber,
        accountName,
        transferDate,
        receiptFilePath,
      ];
}

class GetManualBankTransferListEvent extends ManualBankTransferEvent {
  const GetManualBankTransferListEvent();

  @override
  List<Object?> get props => [];
}

class GetBankDetailsEvent extends ManualBankTransferEvent {
  const GetBankDetailsEvent();

  @override
  List<Object?> get props => [];
}
