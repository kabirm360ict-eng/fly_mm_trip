// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hotel_recheck_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HotelRecheckRequestModel _$HotelRecheckRequestModelFromJson(
  Map<String, dynamic> json,
) => HotelRecheckRequestModel(
  searchId: json['search_id'],
  nights: json['nights'],
  rooms: (json['rooms'] as List<dynamic>?)
      ?.map((e) => RoomRecheckModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$HotelRecheckRequestModelToJson(
  HotelRecheckRequestModel instance,
) => <String, dynamic>{
  'search_id': ?instance.searchId,
  'nights': ?instance.nights,
  'rooms': ?instance.rooms?.map((e) => e.toJson()).toList(),
};

RoomRecheckModel _$RoomRecheckModelFromJson(Map<String, dynamic> json) =>
    RoomRecheckModel(rateKey: json['rate_key'], groupCode: json['group_code']);

Map<String, dynamic> _$RoomRecheckModelToJson(RoomRecheckModel instance) =>
    <String, dynamic>{
      'rate_key': ?instance.rateKey,
      'group_code': ?instance.groupCode,
    };
