import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/hotel_recheck_request_entities.dart';
part 'hotel_recheck_request_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HotelRecheckRequestModel {
  @JsonKey(name: 'search_id')
  final dynamic searchId;
  final dynamic nights;
  final List<RoomRecheckModel>? rooms;

  const HotelRecheckRequestModel({this.searchId, this.nights, this.rooms});

  factory HotelRecheckRequestModel.fromJson(Map<String, dynamic> json) => _$HotelRecheckRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$HotelRecheckRequestModelToJson(this);

  HotelRecheckRequestEntities toEntities() {
    return HotelRecheckRequestEntities(
      searchId: searchId,
      nights: nights,
      rooms: rooms?.map((e) => e.toEntities()).toList(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class RoomRecheckModel {
  @JsonKey(name: 'rate_key')
  final dynamic rateKey;
  @JsonKey(name: 'group_code')
  final dynamic groupCode;

  const RoomRecheckModel({this.rateKey, this.groupCode});

  factory RoomRecheckModel.fromJson(Map<String, dynamic> json) => _$RoomRecheckModelFromJson(json);

  Map<String, dynamic> toJson() => _$RoomRecheckModelToJson(this);

  RoomRecheckEntitites toEntities() {
    return RoomRecheckEntitites(rateKey: rateKey, groupCode: groupCode);
  }
}
