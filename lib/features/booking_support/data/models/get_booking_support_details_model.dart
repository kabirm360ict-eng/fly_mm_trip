import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/get_booking_support_details_entities.dart';
part 'get_booking_support_details_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetBookingSupportDetailsModel {
  final bool? success;
  final GetbookingSupportDetailsDataModel? data;

  const GetBookingSupportDetailsModel({this.success, this.data});

  factory GetBookingSupportDetailsModel.fromJson(Map<String, dynamic> json) => _$GetBookingSupportDetailsModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetBookingSupportDetailsModelToJson(this);

  GetbookingSupportDetailsEntities toEntity() {
    return GetbookingSupportDetailsEntities(success: success, data: data?.toEntity());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetbookingSupportDetailsDataModel {
  final dynamic id;
  @JsonKey(name: "booking_id")
  final dynamic bookingId;
  @JsonKey(name: "pnr_code")
  final dynamic pnrCode;
  @JsonKey(name: "support_type")
  final dynamic supportType;
  final dynamic status;
  @JsonKey(name: "created_at")
  final DateTime? createdAt;
  @JsonKey(name: "created_by")
  final dynamic createdBy;
  @JsonKey(name: "created_by_email")
  final dynamic createdByEmail;
  @JsonKey(name: "closed_by")
  final dynamic closedBy;
  @JsonKey(name: "refund_amount")
  final dynamic refundAmount;
  @JsonKey(name: "adjust_at")
  final dynamic adjustAt;
  @JsonKey(name: "adjusted_by")
  final dynamic adjustedBy;
  @JsonKey(name: "ticket_data")
  final List<dynamic>? ticketData;
  @JsonKey(name: "total_message")
  final dynamic totalMessage;
  @JsonKey(name: "message_data")
  final List<MessageDataModel>? messageData;

  const GetbookingSupportDetailsDataModel({
    this.id,
    this.bookingId,
    this.pnrCode,
    this.supportType,
    this.status,
    this.createdAt,
    this.createdBy,
    this.createdByEmail,
    this.closedBy,
    this.refundAmount,
    this.adjustAt,
    this.adjustedBy,
    this.ticketData,
    this.totalMessage,
    this.messageData,
  });

  factory GetbookingSupportDetailsDataModel.fromJson(Map<String, dynamic> json) => _$GetbookingSupportDetailsDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetbookingSupportDetailsDataModelToJson(this);

  GetbookingSupportDetailsDataEntities toEntity() {
    return GetbookingSupportDetailsDataEntities(
      id: id,
      bookingId: bookingId,
      pnrCode: pnrCode,
      supportType: supportType,
      status: status,
      createdAt: createdAt,
      createdBy: createdBy,
      createdByEmail: createdByEmail,
      closedBy: closedBy,
      refundAmount: refundAmount,
      adjustAt: adjustAt,
      adjustedBy: adjustedBy,
      ticketData: ticketData,
      totalMessage: totalMessage,
      messageData: messageData?.map((x) => x.toEntity()).toList(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class MessageDataModel {
  final dynamic id;
  final dynamic message;
  final List<AttachmentModel>? attachment;
  final dynamic sender;
  @JsonKey(name: "created_at")
  final DateTime? createdAt;

  const MessageDataModel({this.id, this.message, this.attachment, this.sender, this.createdAt});

  factory MessageDataModel.fromJson(Map<String, dynamic> json) => _$MessageDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$MessageDataModelToJson(this);

  MessageDataEntities toEntity() {
    return MessageDataEntities(
      id: id,
      message: message,
      attachment: attachment?.map((x) => x.toEntity()).toList(),
      sender: sender,
      createdAt: createdAt,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class AttachmentModel {
  final dynamic type;
  final dynamic file;

  const AttachmentModel({this.type, this.file});

  factory AttachmentModel.fromJson(Map<String, dynamic> json) => _$AttachmentModelFromJson(json);
  Map<String, dynamic> toJson() => _$AttachmentModelToJson(this);

  AttachmentEntities toEntity() {
    return AttachmentEntities(type: type, file: file);
  }
}
