// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manual_bank_transfer_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManualBankTransferResponseModel _$ManualBankTransferResponseModelFromJson(
  Map<String, dynamic> json,
) => ManualBankTransferResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'],
);

Map<String, dynamic> _$ManualBankTransferResponseModelToJson(
  ManualBankTransferResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data,
};
