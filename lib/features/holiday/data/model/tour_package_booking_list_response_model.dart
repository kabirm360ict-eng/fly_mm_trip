import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/tour_package_booking_list_response_entities.dart';

part 'tour_package_booking_list_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class TourPackageBookingListResponseModel {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<TourPackageBookingListResponseDataModel>? data;

  TourPackageBookingListResponseModel({this.success, this.message, this.total, this.data});

  factory TourPackageBookingListResponseModel.fromJson(Map<String, dynamic> json) => _$TourPackageBookingListResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$TourPackageBookingListResponseModelToJson(this);

  TourPackageBookingListResponseEntities toEntity() {
    return TourPackageBookingListResponseEntities(success: success, message: message, total: total, data: data?.map((e) => e.toEntity()).toList());
  }
}

@JsonSerializable()
class TourPackageBookingListResponseDataModel {
  @JsonKey(name: 'booking_id')
  final dynamic bookingId;
  @JsonKey(name: 'tour_id')
  final dynamic tourId;
  @JsonKey(name: 'travel_date')
  final DateTime? travelDate;
  @JsonKey(name: 'contact_name')
  final dynamic contactName;
  @JsonKey(name: 'contact_email')
  final dynamic contactEmail;
  @JsonKey(name: 'tour_type')
  final dynamic tourType;
  final dynamic status;
  final dynamic title;
  @JsonKey(name: 'adult_price')
  final dynamic adultPrice;
  @JsonKey(name: 'child_price')
  final dynamic childPrice;
  @JsonKey(name: 'traveler_adult')
  final dynamic travelerAdult;
  @JsonKey(name: 'traveler_child')
  final dynamic travelerChild;
  final dynamic discount;
  @JsonKey(name: 'discount_type')
  final dynamic discountType;
  @JsonKey(name: 'booking_ref')
  final dynamic bookingRef;

  TourPackageBookingListResponseDataModel({
    this.bookingId,
    this.tourId,
    this.travelDate,
    this.contactName,
    this.contactEmail,
    this.tourType,
    this.status,
    this.title,
    this.adultPrice,
    this.childPrice,
    this.travelerAdult,
    this.travelerChild,
    this.discount,
    this.discountType,
    this.bookingRef,
  });

  factory TourPackageBookingListResponseDataModel.fromJson(Map<String, dynamic> json) => _$TourPackageBookingListResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$TourPackageBookingListResponseDataModelToJson(this);

  TourPackageBookingListResponseDataEntities toEntity() {
    return TourPackageBookingListResponseDataEntities(
      bookingId: bookingId,
      tourId: tourId,
      travelDate: travelDate,
      contactName: contactName,
      contactEmail: contactEmail,
      tourType: tourType,
      status: status,
      title: title,
      adultPrice: adultPrice,
      childPrice: childPrice,
      travelerAdult: travelerAdult,
      travelerChild: travelerChild,
      discount: discount,
      discountType: discountType,
      bookingRef: bookingRef,
    );
  }
}
