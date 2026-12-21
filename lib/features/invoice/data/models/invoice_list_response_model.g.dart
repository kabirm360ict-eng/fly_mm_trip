// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_list_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvoiceListResponseModel _$InvoiceListResponseModelFromJson(
  Map<String, dynamic> json,
) => InvoiceListResponseModel(
  success: json['success'] as bool?,
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => InvoiceListResponseDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$InvoiceListResponseModelToJson(
  InvoiceListResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

InvoiceListResponseDataModel _$InvoiceListResponseDataModelFromJson(
  Map<String, dynamic> json,
) => InvoiceListResponseDataModel(
  id: json['id'],
  username: json['username'],
  firstName: json['first_name'],
  lastName: json['last_name'],
  email: json['email'],
  phoneNumber: json['phone_number'],
  totalAmount: json['total_amount'],
  refId: json['ref_id'],
  bookingId: json['booking_id'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  emi: json['emi'],
  refType: json['ref_type'],
  due: json['due'],
  invoiceNumber: json['invoice_number'],
  details: json['details'],
  refundAmount: json['refund_amount'],
  invoiceType: json['invoice_type'],
  paymentBy: json['payment_by'],
  paymentGateway: json['payment_gateway'],
  bookingRef: json['booking_ref'],
  pnrCode: json['pnr_code'],
);

Map<String, dynamic> _$InvoiceListResponseDataModelToJson(
  InvoiceListResponseDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'username': ?instance.username,
  'first_name': ?instance.firstName,
  'last_name': ?instance.lastName,
  'email': ?instance.email,
  'phone_number': ?instance.phoneNumber,
  'total_amount': ?instance.totalAmount,
  'ref_id': ?instance.refId,
  'booking_id': ?instance.bookingId,
  'created_at': ?instance.createdAt?.toIso8601String(),
  'emi': ?instance.emi,
  'ref_type': ?instance.refType,
  'due': ?instance.due,
  'invoice_number': ?instance.invoiceNumber,
  'details': ?instance.details,
  'refund_amount': ?instance.refundAmount,
  'invoice_type': ?instance.invoiceType,
  'payment_by': ?instance.paymentBy,
  'payment_gateway': ?instance.paymentGateway,
  'booking_ref': ?instance.bookingRef,
  'pnr_code': ?instance.pnrCode,
};
