import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/umrah_booking_list_response_entities.dart';

part 'umrah_booking_list_response_entities.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class UmrahBookingListResponseModel {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<UmrahBookingListResponseDataModel>? data;

  UmrahBookingListResponseModel({this.success, this.message, this.total, this.data});

  factory UmrahBookingListResponseModel.fromJson(Map<String, dynamic> json) => _$UmrahBookingListResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$UmrahBookingListResponseModelToJson(this);

  UmrahBookingListResponseEntities toEntity() {
    return UmrahBookingListResponseEntities(success: success, message: message, total: total, data: data?.map((e) => e.toEntity()).toList());
  }
}

@JsonSerializable()
class UmrahBookingListResponseDataModel {
  final dynamic id;
  @JsonKey(name: 'booking_id')
  final dynamic bookingId;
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
  @JsonKey(name: 'contact_name')
  final dynamic contactName;
  @JsonKey(name: 'contact_email')
  final dynamic contactEmail;
  @JsonKey(name: 'package_name')
  final dynamic packageName;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  UmrahBookingListResponseDataModel({
    this.id,
    this.bookingId,
    this.umrahId,
    this.travelerAdult,
    this.travelerChild,
    this.pricePerPerson,
    this.discount,
    this.status,
    this.discountType,
    this.contactName,
    this.contactEmail,
    this.packageName,
    this.createdAt,
    this.updatedAt,
  });

  factory UmrahBookingListResponseDataModel.fromJson(Map<String, dynamic> json) => _$UmrahBookingListResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$UmrahBookingListResponseDataModelToJson(this);

  UmrahBookingListResponseDataEntities toEntity() {
    return UmrahBookingListResponseDataEntities(
      id: id,
      bookingId: bookingId,
      umrahId: umrahId,
      travelerAdult: travelerAdult,
      travelerChild: travelerChild,
      pricePerPerson: pricePerPerson,
      discount: discount,
      status: status,
      discountType: discountType,
      contactName: contactName,
      contactEmail: contactEmail,
      packageName: packageName,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
