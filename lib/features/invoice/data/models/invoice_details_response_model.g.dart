// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_details_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvoiceDetailsResponseModel _$InvoiceDetailsResponseModelFromJson(
  Map<String, dynamic> json,
) => InvoiceDetailsResponseModel(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : InvoiceDetailsDataModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$InvoiceDetailsResponseModelToJson(
  InvoiceDetailsResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};

InvoiceDetailsDataModel _$InvoiceDetailsDataModelFromJson(
  Map<String, dynamic> json,
) => InvoiceDetailsDataModel(
  id: json['id'],
  refId: json['ref_id'],
  refType: json['ref_type'],
  totalAmount: json['total_amount'],
  due: json['due'],
  emi: json['emi'],
  details: json['details'],
  invoiceNumber: json['invoice_number'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  firstName: json['first_name'],
  lastName: json['last_name'],
  email: json['email'],
  phoneNumber: json['phone_number'],
  convenienceFee: json['convenience_fee'],
  flightData: json['flight_data'] == null
      ? null
      : FlightDataModel.fromJson(json['flight_data'] as Map<String, dynamic>),
  visaData: json['visa_data'] == null
      ? null
      : VisaDataModel.fromJson(json['visa_data'] as Map<String, dynamic>),
  tourData: json['tour_data'] == null
      ? null
      : TourDataModel.fromJson(json['tour_data'] as Map<String, dynamic>),
  umrahData: json['umrah_data'] == null
      ? null
      : TourDataModel.fromJson(json['umrah_data'] as Map<String, dynamic>),
  moneyReceipt: (json['money_receipt'] as List<dynamic>?)
      ?.map((e) => MoneyReceiptModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$InvoiceDetailsDataModelToJson(
  InvoiceDetailsDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'ref_id': ?instance.refId,
  'ref_type': ?instance.refType,
  'total_amount': ?instance.totalAmount,
  'due': ?instance.due,
  'emi': ?instance.emi,
  'details': ?instance.details,
  'invoice_number': ?instance.invoiceNumber,
  'created_at': ?instance.createdAt?.toIso8601String(),
  'first_name': ?instance.firstName,
  'last_name': ?instance.lastName,
  'email': ?instance.email,
  'phone_number': ?instance.phoneNumber,
  'convenience_fee': ?instance.convenienceFee,
  'flight_data': ?instance.flightData?.toJson(),
  'visa_data': ?instance.visaData?.toJson(),
  'tour_data': ?instance.tourData?.toJson(),
  'umrah_data': ?instance.umrahData?.toJson(),
  'money_receipt': ?instance.moneyReceipt?.map((e) => e.toJson()).toList(),
};

FlightDataModel _$FlightDataModelFromJson(Map<String, dynamic> json) =>
    FlightDataModel(
      baseFare: json['base_fare'],
      totalTax: json['total_tax'],
      ait: json['ait'],
      discount: json['discount'],
      pnrCode: json['pnr_code'],
      payableAmount: json['payable_amount'],
      journeyType: json['journey_type'],
      totalPassenger: json['total_passenger'],
      route: json['route'],
    );

Map<String, dynamic> _$FlightDataModelToJson(FlightDataModel instance) =>
    <String, dynamic>{
      'base_fare': ?instance.baseFare,
      'total_tax': ?instance.totalTax,
      'ait': ?instance.ait,
      'discount': ?instance.discount,
      'pnr_code': ?instance.pnrCode,
      'payable_amount': ?instance.payableAmount,
      'journey_type': ?instance.journeyType,
      'total_passenger': ?instance.totalPassenger,
      'route': ?instance.route,
    };

VisaDataModel _$VisaDataModelFromJson(Map<String, dynamic> json) =>
    VisaDataModel(
      countryName: json['country_name'],
      visaFee: json['visa_fee'],
      processingFee: json['processing_fee'],
      payable: json['payable'],
      totalPassenger: json['total_passenger'],
    );

Map<String, dynamic> _$VisaDataModelToJson(VisaDataModel instance) =>
    <String, dynamic>{
      'country_name': ?instance.countryName,
      'visa_fee': ?instance.visaFee,
      'processing_fee': ?instance.processingFee,
      'payable': ?instance.payable,
      'total_passenger': ?instance.totalPassenger,
    };

MoneyReceiptModel _$MoneyReceiptModelFromJson(Map<String, dynamic> json) =>
    MoneyReceiptModel(
      amount: json['amount'],
      paymentTime: json['payment_time'],
      transactionId: json['transaction_id'],
      paymentType: json['payment_type'],
      details: json['details'],
      paymentId: json['payment_id'],
      invoiceId: json['invoice_id'],
      paymentBy: json['payment_by'],
      paymentGateway: json['payment_gateway'],
      paymentSlip: json['payment_slip'],
    );

Map<String, dynamic> _$MoneyReceiptModelToJson(MoneyReceiptModel instance) =>
    <String, dynamic>{
      'amount': ?instance.amount,
      'payment_time': ?instance.paymentTime,
      'transaction_id': ?instance.transactionId,
      'payment_type': ?instance.paymentType,
      'details': ?instance.details,
      'payment_id': ?instance.paymentId,
      'invoice_id': ?instance.invoiceId,
      'payment_by': ?instance.paymentBy,
      'payment_gateway': ?instance.paymentGateway,
      'payment_slip': ?instance.paymentSlip,
    };

TourDataModel _$TourDataModelFromJson(Map<String, dynamic> json) =>
    TourDataModel(
      tourName: json['tour_name'],
      countryName: json['country_name'],
      travelerAdult: json['traveler_adult'],
      travelerChild: json['traveler_child'],
      adultPrice: json['adult_price'],
      childPrice: json['child_price'],
      discount: json['discount'],
      discountType: json['discount_type'],
    );

Map<String, dynamic> _$TourDataModelToJson(TourDataModel instance) =>
    <String, dynamic>{
      'tour_name': ?instance.tourName,
      'country_name': ?instance.countryName,
      'traveler_adult': ?instance.travelerAdult,
      'traveler_child': ?instance.travelerChild,
      'adult_price': ?instance.adultPrice,
      'child_price': ?instance.childPrice,
      'discount': ?instance.discount,
      'discount_type': ?instance.discountType,
    };
