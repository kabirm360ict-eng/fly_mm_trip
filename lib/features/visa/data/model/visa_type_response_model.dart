import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/visa_type_response_entities.dart';
part 'visa_type_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class VisaTypeResponseModel {
  final bool? success;
  final List<VisaTypeResponseDataModel>? data;

  const VisaTypeResponseModel({this.success, this.data});
  factory VisaTypeResponseModel.fromJson(Map<String, dynamic> json) => _$VisaTypeResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisaTypeResponseModelToJson(this);
  VisaTypeResponseEntities toEntities() => VisaTypeResponseEntities(success: success, data: data?.map((e) => e.toEntities()).toList());
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class VisaTypeResponseDataModel {
  final dynamic id;
  final dynamic name;

  const VisaTypeResponseDataModel({this.id, this.name});
  factory VisaTypeResponseDataModel.fromJson(Map<String, dynamic> json) => _$VisaTypeResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisaTypeResponseDataModelToJson(this);

  VisaTypeResponseDataEntities toEntities() => VisaTypeResponseDataEntities(id: id, name: name);
}