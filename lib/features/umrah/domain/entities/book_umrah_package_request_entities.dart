import 'package:equatable/equatable.dart';

class BookUmrahPackageRequestEntities extends Equatable {
  final dynamic umrahId;
  final dynamic travelerAdult;
  final dynamic travelerChild;
  final dynamic noteFromCustomer;
  final DateTime? travelDate;
  final dynamic doubleRoom;
  final dynamic twinRoom;
  final BookingInfoEntities? bookingInfo;

  const BookUmrahPackageRequestEntities({
    this.umrahId,
    this.travelerAdult,
    this.travelerChild,
    this.noteFromCustomer,
    this.travelDate,
    this.doubleRoom,
    this.twinRoom,
    this.bookingInfo,
  });

  @override
  List<Object?> get props => [umrahId, travelerAdult, travelerChild, noteFromCustomer, travelDate, doubleRoom, twinRoom, bookingInfo];
}

class BookingInfoEntities extends Equatable {
  final dynamic firstName;
  final dynamic email;
  final dynamic phone;
  final dynamic address;

  const BookingInfoEntities({this.firstName, this.email, this.phone, this.address});

  @override
  List<Object?> get props => [firstName, email, phone, address];
}
