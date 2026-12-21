// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'single_dream_destination_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SingleDreamDestinationModel _$SingleDreamDestinationModelFromJson(
  Map<String, dynamic> json,
) => SingleDreamDestinationModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : SingleDreamDestinationDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$SingleDreamDestinationModelToJson(
  SingleDreamDestinationModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

SingleDreamDestinationDataModel _$SingleDreamDestinationDataModelFromJson(
  Map<String, dynamic> json,
) => SingleDreamDestinationDataModel(
  id: json['id'],
  image: json['image'],
  title: json['title'],
  details: json['details'],
  lowestPrice: json['lowest_price'],
  originAirport: json['origin_airport'],
  destinationAirport: json['destination_airport'],
  departureDateFromNow: json['departure_date_from_now'],
  status: json['status'] as bool?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
);

Map<String, dynamic> _$SingleDreamDestinationDataModelToJson(
  SingleDreamDestinationDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'image': ?instance.image,
  'title': ?instance.title,
  'details': ?instance.details,
  'lowest_price': ?instance.lowestPrice,
  'origin_airport': ?instance.originAirport,
  'destination_airport': ?instance.destinationAirport,
  'departure_date_from_now': ?instance.departureDateFromNow,
  'status': ?instance.status,
  'created_at': ?instance.createdAt?.toIso8601String(),
};
