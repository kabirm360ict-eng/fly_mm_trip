import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/visa_country_response_entities.dart';
part 'visa_country_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class VisaCountryResponseModel {
  final bool? success;
  final dynamic total;
  final List<VisaCountryResponseDataModel>? data;

  const VisaCountryResponseModel({this.success, this.total, this.data});

  factory VisaCountryResponseModel.fromJson(Map<String, dynamic> json) => _$VisaCountryResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisaCountryResponseModelToJson(this);

  VisaCountryResponseEntities toEntities() {
    return VisaCountryResponseEntities(success: success, total: total, data: data?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class VisaCountryResponseDataModel {
  final dynamic id;
  final dynamic name;
  final dynamic iso;

  const VisaCountryResponseDataModel({this.id, this.name, this.iso});

  factory VisaCountryResponseDataModel.fromJson(Map<String, dynamic> json) => _$VisaCountryResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisaCountryResponseDataModelToJson(this);

  VisaCountryResponseDataEntities toEntities() {
    return VisaCountryResponseDataEntities(id: id, name: name, iso: iso);
  }
}
