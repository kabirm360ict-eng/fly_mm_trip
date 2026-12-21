import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/umrah_booking_details_response_entities.dart';

part 'umrah_booking_details_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class UmrahBookingDetailsResponseModel {
  final bool? success;
  final dynamic message;
  final UmrahBookingDetailsResponseDataModel? data;

  UmrahBookingDetailsResponseModel({this.success, this.message, this.data});

  factory UmrahBookingDetailsResponseModel.fromJson(Map<String, dynamic> json) => _$UmrahBookingDetailsResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$UmrahBookingDetailsResponseModelToJson(this);

  UmrahBookingDetailsResponseEntities toEntity() {
    return UmrahBookingDetailsResponseEntities(success: success, message: message, data: data?.toEntity());
  }
}

@JsonSerializable()
class UmrahBookingDetailsResponseDataModel {
  @JsonKey(name: 'umrah_id')
  final dynamic umrahId;
  @JsonKey(name: 'traveler_adult')
  final dynamic travelerAdult;
  @JsonKey(name: 'traveler_child')
  final dynamic travelerChild;
  @JsonKey(name: 'price_per_person')
  final dynamic pricePerPerson;
  final dynamic discount;
  final dynamic status;
  @JsonKey(name: 'discount_type')
  final dynamic discountType;
  @JsonKey(name: 'booking_ref')
  final dynamic bookingRef;
  final dynamic id;
  @JsonKey(name: 'booking_id')
  final dynamic bookingId;
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  final dynamic email;
  final dynamic phone;
  final dynamic address;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'package_name')
  final dynamic packageName;
  final dynamic duration;
  @JsonKey(name: 'valid_till_date')
  final DateTime? validTillDate;
  @JsonKey(name: 'group_size')
  final dynamic groupSize;
  @JsonKey(name: 'b2b_price_per_person')
  final dynamic b2BPricePerPerson;
  @JsonKey(name: 'b2c_price_per_person')
  final dynamic b2CPricePerPerson;
  @JsonKey(name: 'b2b_discount')
  final dynamic b2BDiscount;
  @JsonKey(name: 'b2c_discount')
  final dynamic b2CDiscount;
  @JsonKey(name: 'b2b_discount_type')
  final dynamic b2BDiscountType;
  @JsonKey(name: 'b2c_discount_type')
  final dynamic b2CDiscountType;
  @JsonKey(name: 'journey_start_date')
  final DateTime? journeyStartDate;
  @JsonKey(name: 'journey_end_date')
  final DateTime? journeyEndDate;
  @JsonKey(name: 'total_accommodation')
  final dynamic totalAccommodation;
  @JsonKey(name: 'total_destination')
  final dynamic totalDestination;
  @JsonKey(name: 'meeting_point')
  final dynamic meetingPoint;

  UmrahBookingDetailsResponseDataModel({
    this.umrahId,
    this.travelerAdult,
    this.travelerChild,
    this.pricePerPerson,
    this.discount,
    this.status,
    this.discountType,
    this.bookingRef,
    this.id,
    this.bookingId,
    this.firstName,
    this.email,
    this.phone,
    this.address,
    this.createdAt,
    this.packageName,
    this.duration,
    this.validTillDate,
    this.groupSize,
    this.b2BPricePerPerson,
    this.b2CPricePerPerson,
    this.b2BDiscount,
    this.b2CDiscount,
    this.b2BDiscountType,
    this.b2CDiscountType,
    this.journeyStartDate,
    this.journeyEndDate,
    this.totalAccommodation,
    this.totalDestination,
    this.meetingPoint,
  });

  factory UmrahBookingDetailsResponseDataModel.fromJson(Map<String, dynamic> json) => _$UmrahBookingDetailsResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$UmrahBookingDetailsResponseDataModelToJson(this);

  UmrahBookingDetailsResponseDataEntities toEntity() {
    return UmrahBookingDetailsResponseDataEntities(
      umrahId: umrahId,
      travelerAdult: travelerAdult,
      travelerChild: travelerChild,
      pricePerPerson: pricePerPerson,
      discount: discount,
      status: status,
      discountType: discountType,
      bookingRef: bookingRef,
      id: id,
      bookingId: bookingId,
      firstName: firstName,
      email: email,
      phone: phone,
      address: address,
      createdAt: createdAt,
      packageName: packageName,
      duration: duration,
      validTillDate: validTillDate,
      groupSize: groupSize,
      b2BPricePerPerson: b2BPricePerPerson,
      b2CPricePerPerson: b2CPricePerPerson,
      b2BDiscount: b2BDiscount,
      b2CDiscount: b2CDiscount,
      b2BDiscountType: b2BDiscountType,
      b2CDiscountType: b2CDiscountType,
      journeyStartDate: journeyStartDate,
      journeyEndDate: journeyEndDate,
      totalAccommodation: totalAccommodation,
      totalDestination: totalDestination,
      meetingPoint: meetingPoint,
    );
  }
}
