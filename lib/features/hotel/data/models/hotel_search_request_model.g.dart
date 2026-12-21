// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hotel_search_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HotelSearchRequestModel _$HotelSearchRequestModelFromJson(
  Map<String, dynamic> json,
) => HotelSearchRequestModel(
  currency: json['currency'],
  clientNationality: json['client_nationality'],
  destination: json['destination'],
  code: json['code'],
  name: json['name'],
  rooms: (json['rooms'] as List<dynamic>?)
      ?.map((e) => RoomRequestModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  checkin: json['checkin'],
  checkout: json['checkout'],
);

Map<String, dynamic> _$HotelSearchRequestModelToJson(
  HotelSearchRequestModel instance,
) => <String, dynamic>{
  'currency': ?instance.currency,
  'client_nationality': ?instance.clientNationality,
  'destination': ?instance.destination,
  'code': ?instance.code,
  'name': ?instance.name,
  'rooms': ?instance.rooms?.map((e) => e.toJson()).toList(),
  'checkin': ?instance.checkin,
  'checkout': ?instance.checkout,
};

RoomRequestModel _$RoomRequestModelFromJson(Map<String, dynamic> json) =>
    RoomRequestModel(
      adults: json['adults'],
      noOfInfants: json['no_of_infants'],
      childrenAges: json['children_ages'] as List<dynamic>,
    );

Map<String, dynamic> _$RoomRequestModelToJson(RoomRequestModel instance) =>
    <String, dynamic>{
      'adults': ?instance.adults,
      'no_of_infants': ?instance.noOfInfants,
      'children_ages': instance.childrenAges,
    };
