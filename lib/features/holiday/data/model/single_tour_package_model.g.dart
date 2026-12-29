// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'single_tour_package_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SingleTourPackageModel _$SingleTourPackageModelFromJson(
  Map<String, dynamic> json,
) => SingleTourPackageModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : SingleTourPackageDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$SingleTourPackageModelToJson(
  SingleTourPackageModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

SingleTourPackageDataModel _$SingleTourPackageDataModelFromJson(
  Map<String, dynamic> json,
) => SingleTourPackageDataModel(
  id: json['id'],
  cityId: json['city_id'],
  title: json['title'],
  details: json['details'],
  tourType: json['tour_type'],
  duration: json['duration'],
  durationNight: json['duration_night'],
  isFeatured: json['is_featured'] as bool?,
  validTillDate: json['valid_till_date'] == null
      ? null
      : DateTime.parse(json['valid_till_date'] as String),
  groupSize: json['group_size'],
  status: json['status'] as bool?,
  createdBy: json['created_by'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  isDeleted: json['is_deleted'] as bool?,
  itinerary: json['itinerary'],
  cancellationPolicy: json['cancellation_policy'],
  tax: json['tax'],
  generalCondition: json['general_condition'],
  installment: json['installment'],
  b2BAdultPrice: json['b2b_adult_price'],
  b2BChildPrice: json['b2b_child_price'],
  b2CAdultPrice: json['b2c_adult_price'],
  b2CChildPrice: json['b2c_child_price'],
  b2BDiscount: json['b2b_discount'],
  b2CDiscount: json['b2c_discount'],
  b2BDiscountType: json['b2b_discount_type'],
  b2CDiscountType: json['b2c_discount_type'],
  type: json['type'],
  cityName: json['city_name'],
  countryName: json['country_name'],
  photos: (json['photos'] as List<dynamic>?)
      ?.map((e) => PhotoModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  includeServices: (json['include_services'] as List<dynamic>?)
      ?.map((e) => CludeServiceModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  excludeServices: (json['exclude_services'] as List<dynamic>?)
      ?.map((e) => CludeServiceModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  highlightServices: json['highlight_services'] as List<dynamic>?,
);

Map<String, dynamic> _$SingleTourPackageDataModelToJson(
  SingleTourPackageDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'city_id': ?instance.cityId,
  'title': ?instance.title,
  'details': ?instance.details,
  'tour_type': ?instance.tourType,
  'duration': ?instance.duration,
  'duration_night': ?instance.durationNight,
  'is_featured': ?instance.isFeatured,
  'valid_till_date': ?instance.validTillDate?.toIso8601String(),
  'group_size': ?instance.groupSize,
  'status': ?instance.status,
  'created_by': ?instance.createdBy,
  'created_at': ?instance.createdAt?.toIso8601String(),
  'is_deleted': ?instance.isDeleted,
  'itinerary': ?instance.itinerary,
  'cancellation_policy': ?instance.cancellationPolicy,
  'tax': ?instance.tax,
  'general_condition': ?instance.generalCondition,
  'installment': ?instance.installment,
  'b2b_adult_price': ?instance.b2BAdultPrice,
  'b2b_child_price': ?instance.b2BChildPrice,
  'b2c_adult_price': ?instance.b2CAdultPrice,
  'b2c_child_price': ?instance.b2CChildPrice,
  'b2b_discount': ?instance.b2BDiscount,
  'b2c_discount': ?instance.b2CDiscount,
  'b2b_discount_type': ?instance.b2BDiscountType,
  'b2c_discount_type': ?instance.b2CDiscountType,
  'type': ?instance.type,
  'city_name': ?instance.cityName,
  'country_name': ?instance.countryName,
  'photos': ?instance.photos?.map((e) => e.toJson()).toList(),
  'include_services': ?instance.includeServices
      ?.map((e) => e.toJson())
      .toList(),
  'exclude_services': ?instance.excludeServices
      ?.map((e) => e.toJson())
      .toList(),
  'highlight_services': ?instance.highlightServices,
};

CludeServiceModel _$CludeServiceModelFromJson(Map<String, dynamic> json) =>
    CludeServiceModel(id: json['id'], title: json['title']);

Map<String, dynamic> _$CludeServiceModelToJson(CludeServiceModel instance) =>
    <String, dynamic>{'id': ?instance.id, 'title': ?instance.title};

PhotoModel _$PhotoModelFromJson(Map<String, dynamic> json) =>
    PhotoModel(id: json['id'], photo: json['photo']);

Map<String, dynamic> _$PhotoModelToJson(PhotoModel instance) =>
    <String, dynamic>{'id': ?instance.id, 'photo': ?instance.photo};
