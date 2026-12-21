import 'package:equatable/equatable.dart';

class SendMessageResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic data;

  const SendMessageResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class SendMessageAttachmentEntities extends Equatable {
  final dynamic type;
  final dynamic file;

  const SendMessageAttachmentEntities({this.type, this.file});

  @override
  List<Object?> get props => [type, file];
}
