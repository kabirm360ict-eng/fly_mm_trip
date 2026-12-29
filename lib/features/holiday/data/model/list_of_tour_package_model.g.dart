// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_of_tour_package_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListOfTourPackageModel _$ListOfTourPackageModelFromJson(
  Map<String, dynamic> json,
) => ListOfTourPackageModel(
  success: json['success'] as bool?,
  message: json['message'],
  total: json['total'],
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => ListOfTourPackageDataModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$ListOfTourPackageModelToJson(
  ListOfTourPackageModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'total': ?instance.total,
  'data': ?instance.data?.map((e) => e.toJson()).toList(),
};

ListOfTourPackageDataModel _$ListOfTourPackageDataModelFromJson(
  Map<String, dynamic> json,
) => ListOfTourPackageDataModel(
  id: json['id'],
  title: json['title'],
  type: json['type'],
  tourType: json['tour_type'],
  duration: json['duration'],
  durationNight: json['duration_night'],
  details: json['details'],
  validTillDate: json['valid_till_date'] == null
      ? null
      : DateTime.parse(json['valid_till_date'] as String),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  b2BAdultPrice: json['b2b_adult_price'],
  b2CAdultPrice: json['b2c_adult_price'],
  b2CChildPrice: json['b2c_child_price'],
  b2BChildPrice: json['b2b_child_price'],
  b2BDiscount: json['b2b_discount'],
  b2CDiscount: json['b2c_discount'],
  b2BDiscountType: json['b2b_discount_type'],
  b2CDiscountType: json['b2c_discount_type'],
  status: json['status'] as bool?,
  groupSize: json['group_size'],
  cityName: json['city_name'],
  countryName: json['country_name'],
  photo: json['photo'],
);

Map<String, dynamic> _$ListOfTourPackageDataModelToJson(
  ListOfTourPackageDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'title': ?instance.title,
  'type': ?instance.type,
  'tour_type': ?instance.tourType,
  'duration': ?instance.duration,
  'duration_night': ?instance.durationNight,
  'details': ?instance.details,
  'valid_till_date': ?instance.validTillDate?.toIso8601String(),
  'created_at': ?instance.createdAt?.toIso8601String(),
  'b2b_adult_price': ?instance.b2BAdultPrice,
  'b2c_adult_price': ?instance.b2CAdultPrice,
  'b2c_child_price': ?instance.b2CChildPrice,
  'b2b_child_price': ?instance.b2BChildPrice,
  'b2b_discount': ?instance.b2BDiscount,
  'b2c_discount': ?instance.b2CDiscount,
  'b2b_discount_type': ?instance.b2BDiscountType,
  'b2c_discount_type': ?instance.b2CDiscountType,
  'status': ?instance.status,
  'group_size': ?instance.groupSize,
  'city_name': ?instance.cityName,
  'country_name': ?instance.countryName,
  'photo': ?instance.photo,
};
