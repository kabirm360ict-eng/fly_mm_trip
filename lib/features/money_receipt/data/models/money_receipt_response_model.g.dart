// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'money_receipt_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MoneyReceiptResponseModel _$MoneyReceiptResponseModelFromJson(
  Map<String, dynamic> json,
) => MoneyReceiptResponseModel(
  success: json['success'] as bool?,
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) =>
            MoneyReceiptResponseDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$MoneyReceiptResponseModelToJson(
  MoneyReceiptResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

MoneyReceiptResponseDataModel _$MoneyReceiptResponseDataModelFromJson(
  Map<String, dynamic> json,
) => MoneyReceiptResponseDataModel(
  id: json['id'],
  invoiceId: json['invoice_id'],
  amount: json['amount'],
  paymentTime: json['payment_time'],
  transactionId: json['transaction_id'],
  paymentType: json['payment_type'],
  details: json['details'],
  paymentId: json['payment_id'],
  paymentBy: json['payment_by'],
  paymentGateway: json['payment_gateway'],
  paymentSlip: json['payment_slip'],
  username: json['username'],
  email: json['email'],
  phoneNumber: json['phone_number'],
  invoiceNumber: json['invoice_number'],
  bookingRef: json['booking_ref'],
  pnrCode: json['pnr_code'],
);

Map<String, dynamic> _$MoneyReceiptResponseDataModelToJson(
  MoneyReceiptResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'invoice_id': ?instance.invoiceId,
  'amount': ?instance.amount,
  'payment_time': ?instance.paymentTime,
  'transaction_id': ?instance.transactionId,
  'payment_type': ?instance.paymentType,
  'details': ?instance.details,
  'payment_id': ?instance.paymentId,
  'payment_by': ?instance.paymentBy,
  'payment_gateway': ?instance.paymentGateway,
  'payment_slip': ?instance.paymentSlip,
  'username': ?instance.username,
  'email': ?instance.email,
  'phone_number': ?instance.phoneNumber,
  'invoice_number': ?instance.invoiceNumber,
  'booking_ref': ?instance.bookingRef,
  'pnr_code': ?instance.pnrCode,
};
