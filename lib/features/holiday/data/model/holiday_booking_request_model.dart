import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/holiday_booking_request_entities.dart';

part 'holiday_booking_request_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HolidayBookingRequestModel {
  @JsonKey(name: 'tour_id')
  final dynamic tourId;
  @JsonKey(name: 'traveler_adult')
  final dynamic travelerAdult;
  @JsonKey(name: 'traveler_child')
  final dynamic travelerChild;
  @JsonKey(name: 'travel_date')
  final DateTime? travelDate;
  @JsonKey(name: 'double_room')
  final dynamic doubleRoom;
  @JsonKey(name: 'twin_room')
  final dynamic twinRoom;
  @JsonKey(name: 'note_from_customer')
  final dynamic noteFromCustomer;
  @JsonKey(name: 'booking_info')
  final BookingInfoModel? bookingInfo;

  const HolidayBookingRequestModel({
    this.tourId,
    this.travelerAdult,
    this.travelerChild,
    this.travelDate,
    this.doubleRoom,
    this.twinRoom,
    this.noteFromCustomer,
    this.bookingInfo,
  });

  factory HolidayBookingRequestModel.fromJson(Map<String, dynamic> json) => _$HolidayBookingRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$HolidayBookingRequestModelToJson(this);

  factory HolidayBookingRequestModel.fromEntities(HolidayBookingRequestEntities entities) {
    return HolidayBookingRequestModel(
      tourId: entities.tourId,
      travelerAdult: entities.travelerAdult,
      travelerChild: entities.travelerChild,
      travelDate: entities.travelDate,
      doubleRoom: entities.doubleRoom,
      twinRoom: entities.twinRoom,
      noteFromCustomer: entities.noteFromCustomer,
      bookingInfo: entities.bookingInfo != null ? BookingInfoModel.fromEntities(entities.bookingInfo!) : null,
    );
  }

  HolidayBookingRequestEntities toEntity() {
    return HolidayBookingRequestEntities(
      tourId: tourId,
      travelerAdult: travelerAdult,
      travelerChild: travelerChild,
      travelDate: travelDate,
      doubleRoom: doubleRoom,
      twinRoom: twinRoom,
      noteFromCustomer: noteFromCustomer,
      bookingInfo: bookingInfo?.toEntity(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class BookingInfoModel {
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  final dynamic email;
  final dynamic phone;
  final dynamic address;

  const BookingInfoModel({this.firstName, this.email, this.phone, this.address});

  factory BookingInfoModel.fromJson(Map<String, dynamic> json) => _$BookingInfoModelFromJson(json);
  Map<String, dynamic> toJson() {
    final map = Map<String, dynamic>.from(_$BookingInfoModelToJson(this));
    if (address == null || address.toString().trim().isEmpty) {
      map.remove('address');
    }
    return map;
  }

  factory BookingInfoModel.fromEntities(BookingInfo entities) {
    return BookingInfoModel(
      firstName: entities.firstName,
      email: entities.email,
      phone: entities.phone,
      address: (entities.address != null && entities.address.toString().trim().isNotEmpty)
          ? entities.address.toString().trim()
          : null,
    );
  }

  BookingInfo toEntity() {
    return BookingInfo(firstName: firstName, email: email, phone: phone, address: address);
  }
}
