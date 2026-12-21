import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/holiday_country_name_entities.dart';
part 'holiday_country_name_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HolidayCountryNameModel {
  final bool? success;
  final dynamic message;
  final List<HolidayCountryNameDataModel>? data;

  const HolidayCountryNameModel({this.success, this.message, this.data});

  factory HolidayCountryNameModel.fromJson(Map<String, dynamic> json) => _$HolidayCountryNameModelFromJson(json);
  Map<String, dynamic> toJson() => _$HolidayCountryNameModelToJson(this);
  HolidayCountryNameEntities toEntity() =>
      HolidayCountryNameEntities(success: success, message: message, data: data?.map((e) => e.toEntity()).toList());
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HolidayCountryNameDataModel {
  final dynamic id;
  @JsonKey(name: 'country_name')
  final dynamic countryName;
  @JsonKey(name: 'city_code')
  final dynamic cityCode;
  final dynamic iso;

  const HolidayCountryNameDataModel({this.id, this.countryName, this.cityCode, this.iso});

  factory HolidayCountryNameDataModel.fromJson(Map<String, dynamic> json) => _$HolidayCountryNameDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$HolidayCountryNameDataModelToJson(this);

  HolidayCountryNameDataEntities toEntity() =>
      HolidayCountryNameDataEntities(id: id, countryName: countryName, cityCode: cityCode, iso: iso);
}