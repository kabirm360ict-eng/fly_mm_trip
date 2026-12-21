import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/get_visa_list_response_entities.dart';
part 'get_visa_list_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetVisaListResponseModel {
  final bool? success;
  final dynamic total;
  final List<GetVisaListResponseDataModel>? data;

  const GetVisaListResponseModel({this.success, this.total, this.data});

  factory GetVisaListResponseModel.fromJson(Map<String, dynamic> json) => _$GetVisaListResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetVisaListResponseModelToJson(this);

  GetVisaListResponseEntities toEntities() =>
      GetVisaListResponseEntities(success: success, total: total, data: data?.map((e) => e.toEntities()).toList());
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetVisaListResponseDataModel {
  final dynamic id;
  @JsonKey(name: "country_id")
  final dynamic countryId;
  @JsonKey(name: "country_name")
  final dynamic countryName;
  @JsonKey(name: "visa_fee")
  final dynamic visaFee;
  @JsonKey(name: "processing_fee")
  final dynamic processingFee;
  final dynamic type;
  @JsonKey(name: "max_validity")
  final dynamic maxValidity;
  final dynamic description;
  @JsonKey(name: "stay_validity")
  final dynamic stayValidity;
  @JsonKey(name: "processing_type")
  final dynamic processingType;
  final bool? status;
  final dynamic file;

  const GetVisaListResponseDataModel({
    this.id,
    this.countryId,
    this.countryName,
    this.visaFee,
    this.processingFee,
    this.type,
    this.maxValidity,
    this.description,
    this.stayValidity,
    this.processingType,
    this.status,
    this.file,
  });

  factory GetVisaListResponseDataModel.fromJson(Map<String, dynamic> json) => _$GetVisaListResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetVisaListResponseDataModelToJson(this);

  GetVisaListResponseDataEntities toEntities() => GetVisaListResponseDataEntities(
    id: id,
    countryId: countryId,
    countryName: countryName,
    visaFee: visaFee,
    processingFee: processingFee,
    type: type,
    maxValidity: maxValidity,
    description: description,
    stayValidity: stayValidity,
    processingType: processingType,
    status: status,
    file: file,
  );
}
