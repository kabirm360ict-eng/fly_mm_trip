// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_visa_application_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateVisaApplicationResponseModel _$CreateVisaApplicationResponseModelFromJson(
  Map<String, dynamic> json,
) => CreateVisaApplicationResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  invoiceId: json['invoice_id'],
  invoiceNumber: json['invoice_number'],
);

Map<String, dynamic> _$CreateVisaApplicationResponseModelToJson(
  CreateVisaApplicationResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'invoice_id': ?instance.invoiceId,
  'invoice_number': ?instance.invoiceNumber,
};
