import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/airport_response_entities.dart';
part 'airport_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class AirportResponseModel {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<AirportResponseDataModel>? data;

  const AirportResponseModel({
    this.success,
    this.message,
    this.total,
    this.data,
  });
  factory AirportResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AirportResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$AirportResponseModelToJson(this);

  AirportResponseEntities toEntities() {
    return AirportResponseEntities(
      success: success,
      message: message,
      total: total,
      data: data?.map((e) => e.toEntities()).toList(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class AirportResponseDataModel {
  final dynamic id;
  @JsonKey(name: 'country_id')
  final dynamic countryId;
  final dynamic country;
  final dynamic iso;
  final dynamic name;
  @JsonKey(name: 'iata_code')
  final dynamic iataCode;
  @JsonKey(name: 'city_id')
  final dynamic cityId;
  @JsonKey(name: 'city_name')
  final dynamic cityName;

  const AirportResponseDataModel({
    this.id,
    this.countryId,
    this.country,
    this.iso,
    this.name,
    this.iataCode,
    this.cityId,
    this.cityName,
  });

  factory AirportResponseDataModel.fromJson(Map<String, dynamic> json) =>
      _$AirportResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$AirportResponseDataModelToJson(this);

  AirportResponseDataEntities toEntities() {
    return AirportResponseDataEntities(
      id: id,
      countryId: countryId,
      country: country,
      iso: iso,
      name: name,
      iataCode: iataCode,
      cityId: cityId,
      cityName: cityName,
    );
  }
}
