import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/single_dream_destination_entities.dart';
part 'single_dream_destination_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SingleDreamDestinationModel {
  final bool? success;
  final dynamic message;
  final SingleDreamDestinationDataModel? data;

  const SingleDreamDestinationModel({this.success, this.message, this.data});

  factory SingleDreamDestinationModel.fromJson(Map<String, dynamic> json) => _$SingleDreamDestinationModelFromJson(json);
  Map<String, dynamic> toJson() => _$SingleDreamDestinationModelToJson(this);

  SingleDreamDestinationEntities toEntities() {
    return SingleDreamDestinationEntities(success: success, message: message, data: data?.toEntities());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SingleDreamDestinationDataModel {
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
  final bool? status;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  const SingleDreamDestinationDataModel({
    this.id,
    this.image,
    this.title,
    this.details,
    this.lowestPrice,
    this.originAirport,
    this.destinationAirport,
    this.departureDateFromNow,
    this.status,
    this.createdAt,
  });

  factory SingleDreamDestinationDataModel.fromJson(Map<String, dynamic> json) => _$SingleDreamDestinationDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$SingleDreamDestinationDataModelToJson(this);

  SingleDreamDestinationDataEntities toEntities() {
    return SingleDreamDestinationDataEntities(
      id: id,
      image: image,
      title: title,
      details: details,
      lowestPrice: lowestPrice,
      originAirport: originAirport,
      destinationAirport: destinationAirport,
      departureDateFromNow: departureDateFromNow,
      status: status,
      createdAt: createdAt,
    );
  }
}
