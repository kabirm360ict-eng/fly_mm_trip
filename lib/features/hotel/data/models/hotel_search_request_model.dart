import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/hotel_search_request_entities.dart';
part 'hotel_search_request_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HotelSearchRequestModel {
  final dynamic currency;
  @JsonKey(name: 'client_nationality')
  final dynamic clientNationality;
  final dynamic destination;
  final dynamic code;
  final dynamic name;
  final List<RoomRequestModel>? rooms;
  final dynamic checkin;
  final dynamic checkout;

  const HotelSearchRequestModel({
    this.currency,
    this.clientNationality,
    this.destination,
    this.code,
    this.name,
    this.rooms,
    this.checkin,
    this.checkout,
  });

  factory HotelSearchRequestModel.fromJson(Map<String, dynamic> json) => _$HotelSearchRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$HotelSearchRequestModelToJson(this);

  HotelSearchRequestEntities toEntities() {
    return HotelSearchRequestEntities(
      currency: currency,
      clientNationality: clientNationality,
      destination: destination,
      code: code,
      name: name,
      rooms: rooms?.map((e) => e.toEntities()).toList(),
      checkin: checkin,
      checkout: checkout,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class RoomRequestModel {
  final dynamic adults;
  @JsonKey(name: 'no_of_infants')
  final dynamic noOfInfants;
  @JsonKey(name: 'children_ages')
  final List<dynamic> childrenAges;

  const RoomRequestModel({required this.adults, required this.noOfInfants, required this.childrenAges});

  factory RoomRequestModel.fromJson(Map<String, dynamic> json) => _$RoomRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$RoomRequestModelToJson(this);

  RoomRequestEntities toEntities() {
    return RoomRequestEntities(adults: adults, noOfInfants: noOfInfants, childrenAges: childrenAges);
  }
}