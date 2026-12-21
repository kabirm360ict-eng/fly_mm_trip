import 'package:json_annotation/json_annotation.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/create_visa_application_response_entities.dart';
part 'create_visa_application_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class CreateVisaApplicationResponseModel {
  final bool? success;
  final dynamic message;
  @JsonKey(name: 'invoice_id')
  final dynamic invoiceId;
  @JsonKey(name: 'invoice_number')
  final dynamic invoiceNumber;

  const CreateVisaApplicationResponseModel({this.success, this.message, this.invoiceId, this.invoiceNumber});

  factory CreateVisaApplicationResponseModel.fromJson(Map<String, dynamic> json) {
    final model = _$CreateVisaApplicationResponseModelFromJson(json);
    return CreateVisaApplicationResponseModel(
      success: model.success,
      message: model.message,
      invoiceId: json['invoiceId'] ?? model.invoiceId,
      invoiceNumber: model.invoiceNumber ?? json['invoiceNumber'],
    );
  }
  Map<String, dynamic> toJson() => _$CreateVisaApplicationResponseModelToJson(this);

  CreateVisaApplicationResponseEntities toEntities() {
    return CreateVisaApplicationResponseEntities(success: success, message: message, invoiceId: invoiceId, invoiceNumber: invoiceNumber);
  }
}
