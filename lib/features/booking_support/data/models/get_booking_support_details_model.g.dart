// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_booking_support_details_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetBookingSupportDetailsModel _$GetBookingSupportDetailsModelFromJson(
  Map<String, dynamic> json,
) => GetBookingSupportDetailsModel(
  success: json['success'] as bool?,
  data: json['data'] == null
      ? null
      : GetbookingSupportDetailsDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GetBookingSupportDetailsModelToJson(
  GetBookingSupportDetailsModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'data': ?instance.data?.toJson(),
};

GetbookingSupportDetailsDataModel _$GetbookingSupportDetailsDataModelFromJson(
  Map<String, dynamic> json,
) => GetbookingSupportDetailsDataModel(
  id: json['id'],
  bookingId: json['booking_id'],
  pnrCode: json['pnr_code'],
  supportType: json['support_type'],
  status: json['status'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  createdBy: json['created_by'],
  createdByEmail: json['created_by_email'],
  closedBy: json['closed_by'],
  refundAmount: json['refund_amount'],
  adjustAt: json['adjust_at'],
  adjustedBy: json['adjusted_by'],
  ticketData: json['ticket_data'] as List<dynamic>?,
  totalMessage: json['total_message'],
  messageData: (json['message_data'] as List<dynamic>?)
      ?.map((e) => MessageDataModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$GetbookingSupportDetailsDataModelToJson(
  GetbookingSupportDetailsDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'booking_id': ?instance.bookingId,
  'pnr_code': ?instance.pnrCode,
  'support_type': ?instance.supportType,
  'status': ?instance.status,
  'created_at': ?instance.createdAt?.toIso8601String(),
  'created_by': ?instance.createdBy,
  'created_by_email': ?instance.createdByEmail,
  'closed_by': ?instance.closedBy,
  'refund_amount': ?instance.refundAmount,
  'adjust_at': ?instance.adjustAt,
  'adjusted_by': ?instance.adjustedBy,
  'ticket_data': ?instance.ticketData,
  'total_message': ?instance.totalMessage,
  'message_data': ?instance.messageData?.map((e) => e.toJson()).toList(),
};

MessageDataModel _$MessageDataModelFromJson(Map<String, dynamic> json) =>
    MessageDataModel(
      id: json['id'],
      message: json['message'],
      attachment: (json['attachment'] as List<dynamic>?)
          ?.map((e) => AttachmentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      sender: json['sender'],
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$MessageDataModelToJson(MessageDataModel instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'message': ?instance.message,
      'attachment': ?instance.attachment?.map((e) => e.toJson()).toList(),
      'sender': ?instance.sender,
      'created_at': ?instance.createdAt?.toIso8601String(),
    };

AttachmentModel _$AttachmentModelFromJson(Map<String, dynamic> json) =>
    AttachmentModel(type: json['type'], file: json['file']);

Map<String, dynamic> _$AttachmentModelToJson(AttachmentModel instance) =>
    <String, dynamic>{'type': ?instance.type, 'file': ?instance.file};
