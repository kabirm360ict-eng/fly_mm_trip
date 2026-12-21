import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/get_country_entities.dart';
part 'get_country_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetCountryModel {
  final bool? success;
  final dynamic message;
  final List<GetCountryDataModel>? data;

  const GetCountryModel({this.success, this.message, this.data});

  factory GetCountryModel.fromJson(Map<String, dynamic> json) => _$GetCountryModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetCountryModelToJson(this);

  GetCountryEntities toEntities() {
    return GetCountryEntities(success: success, message: message, data: data?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetCountryDataModel {
  final dynamic id;
  final dynamic name;
  final dynamic iso;
  final dynamic iso3;
  @JsonKey(name: 'phone_code')
  final dynamic phoneCode;

  const GetCountryDataModel({this.id, this.name, this.iso, this.iso3, this.phoneCode});

  factory GetCountryDataModel.fromJson(Map<String, dynamic> json) => _$GetCountryDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetCountryDataModelToJson(this);

  GetCountryDataEntities toEntities() {
    return GetCountryDataEntities(id: id, name: name, iso: iso, iso3: iso3, phoneCode: phoneCode);
  }
}
