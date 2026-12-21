import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/single_visa_response_entities.dart';
part 'single_visa_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SingleVisaListResponseModel {
  final bool? success;
  final SingleVisaListResponseDataModel? data;

  const SingleVisaListResponseModel({this.success, this.data});
  factory SingleVisaListResponseModel.fromJson(Map<String, dynamic> json) => _$SingleVisaListResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$SingleVisaListResponseModelToJson(this);
  SingleVisaListResponseEntities toEntities() => SingleVisaListResponseEntities(success: success, data: data?.toEntities());
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SingleVisaListResponseDataModel {
  final dynamic id;
  @JsonKey(name: 'country_id')
  final dynamic countryId;
  @JsonKey(name: 'country_name')
  final dynamic countryName;
  final dynamic iso;
  @JsonKey(name: 'visa_fee')
  final dynamic visaFee;
  @JsonKey(name: 'processing_fee')
  final dynamic processingFee;
  @JsonKey(name: 'max_validity')
  final dynamic maxValidity;
  final dynamic type;
  final dynamic description;
  @JsonKey(name: 'stay_validity')
  final dynamic stayValidity;
  @JsonKey(name: 'visa_mode')
  final dynamic visaMode;
  @JsonKey(name: 'processing_type')
  final dynamic processingType;
  @JsonKey(name: 'documents_details')
  final dynamic documentsDetails;
  final bool? status;
  final dynamic file;
  @JsonKey(name: 'required_fields')
  final RequiredFieldModel? requiredFields;

  const SingleVisaListResponseDataModel({
    this.id,
    this.countryId,
    this.countryName,
    this.iso,
    this.visaFee,
    this.processingFee,
    this.maxValidity,
    this.type,
    this.description,
    this.stayValidity,
    this.visaMode,
    this.processingType,
    this.documentsDetails,
    this.status,
    this.file,
    this.requiredFields,
  });

  factory SingleVisaListResponseDataModel.fromJson(Map<String, dynamic> json) => _$SingleVisaListResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$SingleVisaListResponseDataModelToJson(this);
  SingleVisaListResponseDataEntities toEntities() => SingleVisaListResponseDataEntities(
    id: id,
    countryId: countryId,
    countryName: countryName,
    iso: iso,
    visaFee: visaFee,
    processingFee: processingFee,
    maxValidity: maxValidity,
    type: type,
    description: description,
    stayValidity: stayValidity,
    visaMode: visaMode,
    processingType: processingType,
    documentsDetails: documentsDetails,
    status: status,
    file: file,
    requiredFields: requiredFields?.toEntities(),
  );
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class RequiredFieldModel {
  final dynamic passport;

  const RequiredFieldModel({this.passport});

  factory RequiredFieldModel.fromJson(Map<String, dynamic> json) => _$RequiredFieldModelFromJson(json);
  Map<String, dynamic> toJson() => _$RequiredFieldModelToJson(this);
  RequiredFieldsEntities toEntities() => RequiredFieldsEntities(passport: passport);
}
