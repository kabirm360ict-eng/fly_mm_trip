import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/dream_destination_entities.dart';

part 'dream_destination_response_model.g.dart';

@JsonSerializable(
  includeIfNull: false,
  explicitToJson: true,
  fieldRename: FieldRename.snake,
)
class DreamDestinationResponseModel {
  final bool? success;
  final dynamic message;
  final List<DreamDestinationDataModel>? data;

  const DreamDestinationResponseModel({this.success, this.message, this.data});

  factory DreamDestinationResponseModel.fromJson(Map<String, dynamic> json) =>
      _$DreamDestinationResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$DreamDestinationResponseModelToJson(this);

  DreamDestinationEntities toEntities() {
    return DreamDestinationEntities(
      success: success,
      message: message,
      data: data?.map((e) => e.toEntities()).toList(),
    );
  }
}

@JsonSerializable(
  includeIfNull: false,
  explicitToJson: true,
  fieldRename: FieldRename.snake,
)
class DreamDestinationDataModel {
  final dynamic id;
  final dynamic image;
  final dynamic title;
  final dynamic details;
  @JsonKey(name: 'lowest_price')
  final dynamic lowestPrice;
  @JsonKey(name: 'origin_airport')
  final dynamic originAirport;
  @JsonKey(name: 'destination_airport')
  final dynamic destinationAirport;
  @JsonKey(name: 'departure_date_from_now')
  final dynamic departureDateFromNow;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  final bool? status;

  const DreamDestinationDataModel({
    this.id,
    this.image,
    this.title,
    this.details,
    this.lowestPrice,
    this.originAirport,
    this.destinationAirport,
    this.departureDateFromNow,
    this.createdAt,
    this.status,
  });

  factory DreamDestinationDataModel.fromJson(Map<String, dynamic> json) =>
      _$DreamDestinationDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$DreamDestinationDataModelToJson(this);

  DreamDestinationDataEntities toEntities() {
    return DreamDestinationDataEntities(
      id: id,
      image: image,
      title: title,
      details: details,
      lowestPrice: lowestPrice,
      originAirport: originAirport,
      destinationAirport: destinationAirport,
      departureDateFromNow: departureDateFromNow,
      createdAt: createdAt,
      status: status,
    );
  }
}
