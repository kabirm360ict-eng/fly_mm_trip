// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dream_destination_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DreamDestinationResponseModel _$DreamDestinationResponseModelFromJson(
  Map<String, dynamic> json,
) => DreamDestinationResponseModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => DreamDestinationDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$DreamDestinationResponseModelToJson(
  DreamDestinationResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

DreamDestinationDataModel _$DreamDestinationDataModelFromJson(
  Map<String, dynamic> json,
) => DreamDestinationDataModel(
  id: json['id'],
  image: json['image'],
  title: json['title'],
  details: json['details'],
  lowestPrice: json['lowest_price'],
  originAirport: json['origin_airport'],
  destinationAirport: json['destination_airport'],
  departureDateFromNow: json['departure_date_from_now'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  status: json['status'] as bool?,
);

Map<String, dynamic> _$DreamDestinationDataModelToJson(
  DreamDestinationDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'image': ?instance.image,
  'title': ?instance.title,
  'details': ?instance.details,
  'lowest_price': ?instance.lowestPrice,
  'origin_airport': ?instance.originAirport,
  'destination_airport': ?instance.destinationAirport,
  'departure_date_from_now': ?instance.departureDateFromNow,
  'created_at': ?instance.createdAt?.toIso8601String(),
  'status': ?instance.status,
};
