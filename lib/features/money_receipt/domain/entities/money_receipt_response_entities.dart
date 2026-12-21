import 'package:equatable/equatable.dart';

class MoneyReceiptResponseEntities extends Equatable {
  final bool? success;
  final dynamic total;
  final List<MoneyReceiptResponseDataEntities>? data;

  const MoneyReceiptResponseEntities({this.success, this.total, this.data});

  @override
  List<Object?> get props => [success, total, data];
}

class MoneyReceiptResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic invoiceId;
  final dynamic amount;
  final dynamic paymentTime;
  final dynamic transactionId;
  final dynamic paymentType;
  final dynamic details;
  final dynamic paymentId;
  final dynamic paymentBy;
  final dynamic paymentGateway;
  final dynamic paymentSlip;
  final dynamic username;
  final dynamic email;
  final dynamic phoneNumber;
  final dynamic invoiceNumber;
  final dynamic bookingRef;
  final dynamic pnrCode;

  const MoneyReceiptResponseDataEntities({
    this.id,
    this.invoiceId,
    this.amount,
    this.paymentTime,
    this.transactionId,
    this.paymentType,
    this.details,
    this.paymentId,
    this.paymentBy,
    this.paymentGateway,
    this.paymentSlip,
    this.username,
    this.email,
    this.phoneNumber,
    this.invoiceNumber,
    this.bookingRef,
    this.pnrCode,
  });

  @override
  List<Object?> get props => [
    id,
    invoiceId,
    amount,
    paymentTime,
    transactionId,
    paymentType,
    details,
    paymentId,
    paymentBy,
    paymentGateway,
    paymentSlip,
    username,
    email,
    phoneNumber,
    invoiceNumber,
    bookingRef,
    pnrCode,
  ];
}

// enum PaymentGateway { BKASH, BRAC, EBL, SSL }
