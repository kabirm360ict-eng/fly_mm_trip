import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/hotel_location_entities.dart';
part 'hotel_location_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HotelLocationResponseModel {
  final bool? success;
  final dynamic message;
  final List<HotelLocationResponseDataModel>? data;

  const HotelLocationResponseModel({this.success, this.message, this.data});

  factory HotelLocationResponseModel.fromJson(Map<String, dynamic> json) => _$HotelLocationResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$HotelLocationResponseModelToJson(this);

  HotelLocationResponseEntities toEntities() {
    return HotelLocationResponseEntities(success: success, message: message, data: data?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HotelLocationResponseDataModel {
  final dynamic id;
  final dynamic name;
  final dynamic code;
  @JsonKey(name: 'star_category')
  final dynamic starCategory;
  final dynamic type;
  @JsonKey(name: 'city_code')
  final dynamic cityCode;
  @JsonKey(name: 'city_name')
  final dynamic cityName;
  @JsonKey(name: 'country_code')
  final dynamic countryCode;
  @JsonKey(name: 'country_name')
  final dynamic countryName;

  const HotelLocationResponseDataModel({
    this.id,
    this.name,
    this.code,
    this.starCategory,
    this.type,
    this.cityCode,
    this.cityName,
    this.countryCode,
    this.countryName,
  });

  factory HotelLocationResponseDataModel.fromJson(Map<String, dynamic> json) => _$HotelLocationResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$HotelLocationResponseDataModelToJson(this);

  HotelLocationResponseDataEntities toEntities() {
    return HotelLocationResponseDataEntities(
      id: id,
      name: name,
      code: code,
      starCategory: starCategory,
      type: type,
      cityCode: cityCode,
      cityName: cityName,
      countryCode: countryCode,
      countryName: countryName,
    );
  }
}
