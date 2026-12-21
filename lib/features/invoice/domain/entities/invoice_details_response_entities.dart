import 'package:equatable/equatable.dart';

class InvoiceDetailsResponseEntities extends Equatable {
  final bool? success;
  final InvoiceDetailsDataEntities? data;

  const InvoiceDetailsResponseEntities({this.success, this.data});

  @override
  List<Object?> get props => [success, data];
}

class InvoiceDetailsDataEntities extends Equatable {
  final dynamic id;
  final dynamic refId;
  final dynamic refType;
  final dynamic totalAmount;
  final dynamic due;
  final dynamic emi;
  final dynamic details;
  final dynamic invoiceNumber;
  final DateTime? createdAt;
  final dynamic firstName;
  final dynamic lastName;
  final dynamic email;
  final dynamic phoneNumber;
  final dynamic convenienceFee;
  final FlightDataEntities? flightData;
  final VisaDataEntities? visaData;
  final TourDataEntities? tourData;
  final TourDataEntities? umrahData;
  final List<MoneyReceiptEntities>? moneyReceipt;

  const InvoiceDetailsDataEntities({
    this.id,
    this.refId,
    this.refType,
    this.totalAmount,
    this.due,
    this.emi,
    this.details,
    this.invoiceNumber,
    this.createdAt,
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
    this.convenienceFee,
    this.flightData,
    this.visaData,
    this.tourData,
    this.umrahData,
    this.moneyReceipt,
  });

  @override
  List<Object?> get props => [
    id,
    refId,
    refType,
    totalAmount,
    due,
    emi,
    details,
    invoiceNumber,
    createdAt,
    firstName,
    lastName,
    email,
    phoneNumber,
    convenienceFee,
    flightData,
    visaData,
    tourData,
    umrahData,
    moneyReceipt,
  ];
}

class FlightDataEntities extends Equatable {
  final dynamic baseFare;
  final dynamic totalTax;
  final dynamic ait;
  final dynamic discount;
  final dynamic pnrCode;
  final dynamic payableAmount;
  final dynamic journeyType;
  final dynamic totalPassenger;
  final dynamic route;

  const FlightDataEntities({
    this.baseFare,
    this.totalTax,
    this.ait,
    this.discount,
    this.pnrCode,
    this.payableAmount,
    this.journeyType,
    this.totalPassenger,
    this.route,
  });

  @override
  List<Object?> get props => [baseFare, totalTax, ait, discount, pnrCode, payableAmount, journeyType, totalPassenger, route];
}

class VisaDataEntities extends Equatable {
  final dynamic countryName;
  final dynamic visaFee;
  final dynamic processingFee;
  final dynamic payable;
  final dynamic totalPassenger;

  const VisaDataEntities({
    this.countryName,
    this.visaFee,
    this.processingFee,
    this.payable,
    this.totalPassenger,
  });

  @override
  List<Object?> get props => [
    countryName,
    visaFee,
    processingFee,
    payable,
    totalPassenger,
  ];
}

class MoneyReceiptEntities extends Equatable {
  final dynamic amount;
  final dynamic paymentTime;
  final dynamic transactionId;
  final dynamic paymentType;
  final dynamic details;
  final dynamic paymentId;
  final dynamic invoiceId;
  final dynamic paymentBy;
  final dynamic paymentGateway;
  final dynamic paymentSlip;

  const MoneyReceiptEntities({
    this.amount,
    this.paymentTime,
    this.transactionId,
    this.paymentType,
    this.details,
    this.paymentId,
    this.invoiceId,
    this.paymentBy,
    this.paymentGateway,
    this.paymentSlip,
  });

  @override
  List<Object?> get props => [
    amount,
    paymentTime,
    transactionId,
    paymentType,
    details,
    paymentId,
    invoiceId,
    paymentBy,
    paymentGateway,
    paymentSlip,
  ];
}

class TourDataEntities extends Equatable {
  final dynamic tourName;
  final dynamic countryName;
  final dynamic travelerAdult;
  final dynamic travelerChild;
  final dynamic adultPrice;
  final dynamic childPrice;
  final dynamic discount;
  final dynamic discountType;

  const TourDataEntities({
    this.tourName,
    this.countryName,
    this.travelerAdult,
    this.travelerChild,
    this.adultPrice,
    this.childPrice,
    this.discount,
    this.discountType,
  });

  @override
  List<Object?> get props => [
    tourName,
    countryName,
    travelerAdult,
    travelerChild,
    adultPrice,
    childPrice,
    discount,
    discountType,
  ];
}
