// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_message_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendMessageResponseModel _$SendMessageResponseModelFromJson(
  Map<String, dynamic> json,
) => SendMessageResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'],
);

Map<String, dynamic> _$SendMessageResponseModelToJson(
  SendMessageResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data,
};

SendMessageAttachmentModel _$SendMessageAttachmentModelFromJson(
  Map<String, dynamic> json,
) => SendMessageAttachmentModel(type: json['type'], file: json['file']);

Map<String, dynamic> _$SendMessageAttachmentModelToJson(
  SendMessageAttachmentModel instance,
) => <String, dynamic>{'type': ?instance.type, 'file': ?instance.file};
