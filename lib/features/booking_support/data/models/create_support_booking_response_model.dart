import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/create_support_booking_response_entities.dart';
part 'create_support_booking_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class CreateSupportBookingResponseModel {
  final bool? success;
  final dynamic message;
  final CreateSupportBookingResponseDataModel? data;

  const CreateSupportBookingResponseModel({this.success, this.message, this.data});

  factory CreateSupportBookingResponseModel.fromJson(Map<String, dynamic> json) => _$CreateSupportBookingResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$CreateSupportBookingResponseModelToJson(this);

  CreateSupportBookingResponseEntities toEntity() =>
      CreateSupportBookingResponseEntities(success: success, message: message, data: data?.toEntity());
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class CreateSupportBookingResponseDataModel {
  final dynamic id;
  final dynamic attachmentsJson;

  const CreateSupportBookingResponseDataModel({this.id, this.attachmentsJson});

  factory CreateSupportBookingResponseDataModel.fromJson(Map<String, dynamic> json) =>
      _$CreateSupportBookingResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$CreateSupportBookingResponseDataModelToJson(this);

  CreateSupportBookingResponseDataEntities toEntity() => CreateSupportBookingResponseDataEntities(id: id, attachmentsJson: attachmentsJson);
}