import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/send_message_response_entities.dart';
part 'send_message_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SendMessageResponseModel {
  final bool? success;
  final dynamic message;
  final dynamic data;

  SendMessageResponseModel({this.success, this.message, this.data});

  factory SendMessageResponseModel.fromJson(Map<String, dynamic> json) => _$SendMessageResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$SendMessageResponseModelToJson(this);

  SendMessageResponseEntities toEntity() {
    dynamic parsedData = data;
    if (data is List) {
      parsedData = (data as List).map((x) {
        if (x is SendMessageAttachmentModel) return x.toEntity();
        if (x is Map<String, dynamic>) return SendMessageAttachmentModel.fromJson(x).toEntity();
        return x;
      }).toList();
    }
    return SendMessageResponseEntities(success: success, message: message, data: parsedData);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SendMessageAttachmentModel {
  final dynamic type;
  final dynamic file;

  SendMessageAttachmentModel({this.type, this.file});

  factory SendMessageAttachmentModel.fromJson(Map<String, dynamic> json) => _$SendMessageAttachmentModelFromJson(json);
  Map<String, dynamic> toJson() => _$SendMessageAttachmentModelToJson(this);

  SendMessageAttachmentEntities toEntity() {
    return SendMessageAttachmentEntities(type: type, file: file);
  }
}