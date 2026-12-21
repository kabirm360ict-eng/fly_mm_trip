import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/book_umrah_package_request_entities.dart';

part 'book_umrah_package_request_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class BookUmrahPackageRequestModel {
  @JsonKey(name: 'umrah_id')
  final dynamic umrahId;
  @JsonKey(name: 'traveler_adult')
  final dynamic travelerAdult;
  @JsonKey(name: 'traveler_child')
  final dynamic travelerChild;
  @JsonKey(name: 'note_from_customer')
  final dynamic noteFromCustomer;
  @JsonKey(name: 'travel_date')
  final DateTime? travelDate;
  @JsonKey(name: 'double_room')
  final dynamic doubleRoom;
  @JsonKey(name: 'twin_room')
  final dynamic twinRoom;
  @JsonKey(name: 'booking_info')
  final BookingInfoModel? bookingInfo;

  BookUmrahPackageRequestModel({
    this.umrahId,
    this.travelerAdult,
    this.travelerChild,
    this.noteFromCustomer,
    this.travelDate,
    this.doubleRoom,
    this.twinRoom,
    this.bookingInfo,
  });

  factory BookUmrahPackageRequestModel.fromJson(Map<String, dynamic> json) => _$BookUmrahPackageRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$BookUmrahPackageRequestModelToJson(this);

  factory BookUmrahPackageRequestModel.fromEntity(BookUmrahPackageRequestEntities entity) => BookUmrahPackageRequestModel(
    umrahId: entity.umrahId,
    travelerAdult: entity.travelerAdult,
    travelerChild: entity.travelerChild,
    noteFromCustomer: entity.noteFromCustomer,
    travelDate: entity.travelDate,
    doubleRoom: entity.doubleRoom,
    twinRoom: entity.twinRoom,
    bookingInfo: entity.bookingInfo != null ? BookingInfoModel.fromEntity(entity.bookingInfo!) : null,
  );
}

@JsonSerializable()
class BookingInfoModel {
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  final dynamic email;
  final dynamic phone;
  final dynamic address;

  BookingInfoModel({this.firstName, this.email, this.phone, this.address});

  factory BookingInfoModel.fromJson(Map<String, dynamic> json) => _$BookingInfoModelFromJson(json);
  Map<String, dynamic> toJson() {
    final map = Map<String, dynamic>.from(_$BookingInfoModelToJson(this));
    if (address == null || address.toString().trim().isEmpty) {
      map.remove('address');
    }
    return map;
  }

  factory BookingInfoModel.fromEntity(BookingInfoEntities entity) =>
      BookingInfoModel(
        firstName: entity.firstName,
        email: entity.email,
        phone: entity.phone,
        address: (entity.address != null && entity.address.toString().trim().isNotEmpty)
            ? entity.address.toString().trim()
            : null,
      );
}
