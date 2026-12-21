// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ssl_payment_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SslPaymentResponseModel _$SslPaymentResponseModelFromJson(
  Map<String, dynamic> json,
) => SslPaymentResponseModel(
  success: json['success'] as bool?,
  redirectUrl: json['redirect_url'],
);

Map<String, dynamic> _$SslPaymentResponseModelToJson(
  SslPaymentResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'redirect_url': ?instance.redirectUrl,
};
