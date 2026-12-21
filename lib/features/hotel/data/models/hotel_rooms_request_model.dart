import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/hotel_rooms_request_entitites.dart';
part 'hotel_rooms_request_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HotelRoomsRequestModel {
  final dynamic hcode;
  @JsonKey(name: 'search_id')
  final dynamic searchId;

  const HotelRoomsRequestModel({this.hcode, this.searchId});

  factory HotelRoomsRequestModel.fromJson(Map<String, dynamic> json) => _$HotelRoomsRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$HotelRoomsRequestModelToJson(this);

  HotelRoomsRequestEntities toEntities() {
    return HotelRoomsRequestEntities(hcode: hcode, searchId: searchId);
  }
}
