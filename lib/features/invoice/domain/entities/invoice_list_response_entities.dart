import 'package:equatable/equatable.dart';

class InvoiceListResponseEntities extends Equatable {
  final bool? success;
  final dynamic total;
  final List<InvoiceListResponseDataEntities>? data;

  const InvoiceListResponseEntities({this.success, this.total, this.data});
  @override
  List<Object?> get props => [success, total, data];
}

class InvoiceListResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic username;
  final dynamic firstName;
  final dynamic lastName;
  final dynamic email;
  final dynamic phoneNumber;
  final dynamic totalAmount;
  final dynamic refId;
  final dynamic bookingId;
  final DateTime? createdAt;
  final dynamic emi;
  final dynamic refType;
  final dynamic due;
  final dynamic invoiceNumber;
  final dynamic details;
  final dynamic refundAmount;
  final dynamic invoiceType;
  final dynamic paymentBy;
  final dynamic paymentGateway;
  final dynamic bookingRef;
  final dynamic pnrCode;

  const InvoiceListResponseDataEntities({
    this.id,
    this.username,
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
    this.totalAmount,
    this.refId,
    this.bookingId,
    this.createdAt,
    this.emi,
    this.refType,
    this.due,
    this.invoiceNumber,
    this.details,
    this.refundAmount,
    this.invoiceType,
    this.paymentBy,
    this.paymentGateway,
    this.bookingRef,
    this.pnrCode,
  });

  @override
  List<Object?> get props => [
    id,
    username,
    firstName,
    lastName,
    email,
    phoneNumber,
    totalAmount,
    refId,
    bookingId,
    createdAt,
    emi,
    refType,
    due,
    invoiceNumber,
    details,
    refundAmount,
    invoiceType,
    paymentBy,
    paymentGateway,
    bookingRef,
    pnrCode,
  ];
}

// enum Email { MAHIN_M360_ICT_GMAIL_COM }

// enum FirstName { MAHIN }

// enum InvoiceType { REFUND, REISSUE, SALE }

// enum LastName { MAHFIZ }

// enum PaymentGateway { BKASH, BRAC, EBL, SSL }

// enum RefType { FLIGHT, PAYMENT_LINK }

// enum Username { MAHIN_DEV }
