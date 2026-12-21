import 'package:equatable/equatable.dart';

class HolidayBookingRequestEntities extends Equatable {
  final dynamic tourId;
  final dynamic travelerAdult;
  final dynamic travelerChild;
  final DateTime? travelDate;
  final dynamic doubleRoom;
  final dynamic twinRoom;
  final dynamic noteFromCustomer;
  final BookingInfo? bookingInfo;

  const HolidayBookingRequestEntities({
    this.tourId,
    this.travelerAdult,
    this.travelerChild,
    this.travelDate,
    this.doubleRoom,
    this.twinRoom,
    this.noteFromCustomer,
    this.bookingInfo,
  });

  @override
  List<Object?> get props => [tourId, travelerAdult, travelerChild, travelDate, doubleRoom, twinRoom, noteFromCustomer, bookingInfo];
}

class BookingInfo extends Equatable {
  final dynamic firstName;
  final dynamic email;
  final dynamic phone;
  final dynamic address;

  const BookingInfo({this.firstName, this.email, this.phone, this.address});

  @override
  List<Object?> get props => [firstName, email, phone, address];
}
