// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tour_package_booking_details_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TourPackageBookingDetailsResponseModel
_$TourPackageBookingDetailsResponseModelFromJson(Map<String, dynamic> json) =>
    TourPackageBookingDetailsResponseModel(
      success: json['success'] as bool?,
      message: json['message'],
      data: json['data'] == null
          ? null
          : TourPackageBookingDetailsResponseDataModel.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$TourPackageBookingDetailsResponseModelToJson(
  TourPackageBookingDetailsResponseModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

TourPackageBookingDetailsResponseDataModel
_$TourPackageBookingDetailsResponseDataModelFromJson(
  Map<String, dynamic> json,
) => TourPackageBookingDetailsResponseDataModel(
  id: json['id'],
  tourId: json['tour_id'],
  userId: json['user_id'],
  travelerAdult: json['traveler_adult'],
  travelerChild: json['traveler_child'],
  adultPrice: json['adult_price'],
  childPrice: json['child_price'],
  discount: json['discount'],
  discountType: json['discount_type'],
  noteFromCustomer: json['note_from_customer'],
  travelDate: json['travel_date'] == null
      ? null
      : DateTime.parse(json['travel_date'] as String),
  doubleRoom: json['double_room'],
  twinRoom: json['twin_room'],
  status: json['status'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  firstName: json['first_name'],
  email: json['email'],
  phone: json['phone'],
  address: json['address'],
  contactCreatedAt: json['contact_created_at'] == null
      ? null
      : DateTime.parse(json['contact_created_at'] as String),
  title: json['title'],
  details: json['details'],
  tourType: json['tour_type'],
  duration: json['duration'],
  isFeatured: json['is_featured'] as bool?,
  validTillDate: json['valid_till_date'] == null
      ? null
      : DateTime.parse(json['valid_till_date'] as String),
  groupSize: json['group_size'],
  tourStatus: json['tour_status'] as bool?,
  cityName: json['city_name'],
  lat: (json['lat'] as num?)?.toDouble(),
  lng: (json['lng'] as num?)?.toDouble(),
  countryName: json['country_name'],
  bookingRef: json['booking_ref'],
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

Map<String, dynamic> _$TourPackageBookingDetailsResponseDataModelToJson(
  TourPackageBookingDetailsResponseDataModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'tour_id': instance.tourId,
  'user_id': instance.userId,
  'traveler_adult': instance.travelerAdult,
  'traveler_child': instance.travelerChild,
  'adult_price': instance.adultPrice,
  'child_price': instance.childPrice,
  'discount': instance.discount,
  'discount_type': instance.discountType,
  'note_from_customer': instance.noteFromCustomer,
  'travel_date': instance.travelDate?.toIso8601String(),
  'double_room': instance.doubleRoom,
  'twin_room': instance.twinRoom,
  'status': instance.status,
  'created_at': instance.createdAt?.toIso8601String(),
  'first_name': instance.firstName,
  'email': instance.email,
  'phone': instance.phone,
  'address': instance.address,
  'contact_created_at': instance.contactCreatedAt?.toIso8601String(),
  'title': instance.title,
  'details': instance.details,
  'tour_type': instance.tourType,
  'duration': instance.duration,
  'is_featured': instance.isFeatured,
  'valid_till_date': instance.validTillDate?.toIso8601String(),
  'group_size': instance.groupSize,
  'tour_status': instance.tourStatus,
  'city_name': instance.cityName,
  'lat': instance.lat,
  'lng': instance.lng,
  'country_name': instance.countryName,
  'booking_ref': instance.bookingRef,
  'photos': instance.photos,
  'include_services': instance.includeServices,
  'exclude_services': instance.excludeServices,
  'highlight_services': instance.highlightServices,
};

CludeServiceModel _$CludeServiceModelFromJson(Map<String, dynamic> json) =>
    CludeServiceModel(id: json['id'], title: json['title']);

Map<String, dynamic> _$CludeServiceModelToJson(CludeServiceModel instance) =>
    <String, dynamic>{'id': instance.id, 'title': instance.title};

PhotoModel _$PhotoModelFromJson(Map<String, dynamic> json) =>
    PhotoModel(id: json['id'], photo: json['photo']);

Map<String, dynamic> _$PhotoModelToJson(PhotoModel instance) =>
    <String, dynamic>{'id': instance.id, 'photo': instance.photo};
