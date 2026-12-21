import 'package:equatable/equatable.dart';

class GetbookingSupportDetailsEntities extends Equatable {
  final bool? success;
  final GetbookingSupportDetailsDataEntities? data;

  const GetbookingSupportDetailsEntities({this.success, this.data});

  @override
  List<Object?> get props => [success, data];
}

class GetbookingSupportDetailsDataEntities extends Equatable {
  final dynamic id;
  final dynamic bookingId;
  final dynamic pnrCode;
  final dynamic supportType;
  final dynamic status;
  final DateTime? createdAt;
  final dynamic createdBy;
  final dynamic createdByEmail;
  final dynamic closedBy;
  final dynamic refundAmount;
  final dynamic adjustAt;
  final dynamic adjustedBy;
  final List<dynamic>? ticketData;
  final dynamic totalMessage;
  final List<MessageDataEntities>? messageData;

  const GetbookingSupportDetailsDataEntities({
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

  @override
  List<Object?> get props => [
    id,
    bookingId,
    pnrCode,
    supportType,
    status,
    createdAt,
    createdBy,
    createdByEmail,
    closedBy,
    refundAmount,
    adjustAt,
    adjustedBy,
    ticketData,
    totalMessage,
    messageData,
  ];
}

class MessageDataEntities extends Equatable {
  final dynamic id;
  final dynamic message;
  final List<AttachmentEntities>? attachment;
  final dynamic sender;
  final DateTime? createdAt;

  const MessageDataEntities({this.id, this.message, this.attachment, this.sender, this.createdAt});

  @override
  List<Object?> get props => [id, message, attachment, sender, createdAt];
}

class AttachmentEntities extends Equatable {
  final dynamic type;
  final dynamic file;

  const AttachmentEntities({this.type, this.file});

  @override
  List<Object?> get props => [type, file];
}
