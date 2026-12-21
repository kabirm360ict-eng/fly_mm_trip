import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/get_city_response_entities.dart';
part 'get_city_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetCityResponseModel {
  final bool? success;
  final dynamic message;
  final List<GetCityResponseDataModel>? data;

  const GetCityResponseModel({this.success, this.message, this.data});

  factory GetCityResponseModel.fromJson(Map<String, dynamic> json) => _$GetCityResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetCityResponseModelToJson(this);

  GetCityResponseEntities toEntity() {
    return GetCityResponseEntities(success: success, message: message, data: data?.map((e) => e.toEntity()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetCityResponseDataModel {
  final dynamic id;
  final dynamic name;

  const GetCityResponseDataModel({this.id, this.name});

  factory GetCityResponseDataModel.fromJson(Map<String, dynamic> json) => _$GetCityResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$GetCityResponseDataModelToJson(this);

  GetCityResponseDataEntities toEntity() {
    return GetCityResponseDataEntities(id: id, name: name);
  }
}
