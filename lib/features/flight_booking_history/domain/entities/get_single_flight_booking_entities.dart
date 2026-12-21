import 'package:equatable/equatable.dart';

class GetSingleFlightBookingEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final GetSingleFlightBookingDataEntities? data;

  const GetSingleFlightBookingEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class GetSingleFlightBookingDataEntities extends Equatable {
  final dynamic id;
  final dynamic createdBy;
  final dynamic userId;
  final dynamic firstName;
  final dynamic lastName;
  final dynamic email;
  final dynamic phoneNumber;
  final dynamic pnrCode;
  final dynamic totalPassenger;
  final dynamic status;
  final dynamic bookingStatus;
  final dynamic baseFare;
  final dynamic totalTax;
  final dynamic payableAmount;
  final dynamic ait;
  final dynamic discount;
  final dynamic journeyType;
  final DateTime? createdAt;
  final dynamic convenienceFee;
  final dynamic api;
  final dynamic route;
  final dynamic lastTime;
  final dynamic bookingRef;
  final dynamic airlinePnr;
  final VendorPriceEntities? vendorPrice;
  final dynamic due;
  final dynamic invoiceId;
  final dynamic invoiceNumber;
  final dynamic paymentMethod;
  final dynamic paidAmount;
  final dynamic apiBookingRef;
  final dynamic ticketIssuedOn;
  final dynamic apiRawData;
  final dynamic parentBookingId;
  final dynamic parentBookingRef;
  final List<SegmentEntities>? segment;
  final List<TravelerEntities>? traveler;
  final List<dynamic>? ssr;

  const GetSingleFlightBookingDataEntities({
    this.id,
    this.createdBy,
    this.userId,
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
    this.pnrCode,
    this.totalPassenger,
    this.status,
    this.bookingStatus,
    this.baseFare,
    this.totalTax,
    this.payableAmount,
    this.ait,
    this.discount,
    this.journeyType,
    this.createdAt,
    this.convenienceFee,
    this.api,
    this.route,
    this.lastTime,
    this.bookingRef,
    this.airlinePnr,
    this.vendorPrice,
    this.due,
    this.invoiceId,
    this.invoiceNumber,
    this.paymentMethod,
    this.paidAmount,
    this.apiBookingRef,
    this.ticketIssuedOn,
    this.apiRawData,
    this.parentBookingId,
    this.parentBookingRef,
    this.segment,
    this.traveler,
    this.ssr,
  });

  @override
  List<Object?> get props => [
    id,
    createdBy,
    userId,
    firstName,
    lastName,
    email,
    phoneNumber,
    pnrCode,
    totalPassenger,
    status,
    bookingStatus,
    baseFare,
    totalTax,
    payableAmount,
    ait,
    discount,
    journeyType,
    createdAt,
    convenienceFee,
    api,
    route,
    lastTime,
    bookingRef,
    airlinePnr,
    vendorPrice,
    due,
    invoiceId,
    invoiceNumber,
    paymentMethod,
    paidAmount,
    apiBookingRef,
    ticketIssuedOn,
    apiRawData,
    parentBookingId,
    parentBookingRef,
    segment,
    traveler,
    ssr,
  ];
}

class SegmentEntities extends Equatable {
  final dynamic id;
  final dynamic flightBookingId;
  final dynamic flightNumber;
  final dynamic airline;
  final dynamic airlineCode;
  final dynamic airlineLogo;
  final dynamic origin;
  final dynamic destination;
  final dynamic segmentClass;
  final dynamic baggage;
  final DateTime? departureDate;
  final DateTime? arrivalDate;
  final dynamic departureTime;
  final dynamic arrivalTime;
  final dynamic aircraft;
  final dynamic duration;
  final dynamic departureTerminal;
  final dynamic arrivalTerminal;
  final dynamic segmentKey;

  const SegmentEntities({
    this.id,
    this.flightBookingId,
    this.flightNumber,
    this.airline,
    this.airlineCode,
    this.airlineLogo,
    this.origin,
    this.destination,
    this.segmentClass,
    this.baggage,
    this.departureDate,
    this.arrivalDate,
    this.departureTime,
    this.arrivalTime,
    this.aircraft,
    this.duration,
    this.departureTerminal,
    this.arrivalTerminal,
    this.segmentKey,
  });

  @override
  List<Object?> get props => [
    id,
    flightBookingId,
    flightNumber,
    airline,
    airlineCode,
    airlineLogo,
    origin,
    destination,
    segmentClass,
    baggage,
    departureDate,
    arrivalDate,
    departureTime,
    arrivalTime,
    aircraft,
    duration,
    departureTerminal,
    arrivalTerminal,
    segmentKey,
  ];
}

class TravelerEntities extends Equatable {
  final dynamic id;
  final dynamic flightBookingId;
  final dynamic title;
  final dynamic firstName;
  final dynamic lastName;
  final dynamic type;
  final DateTime? dateOfBirth;
  final dynamic gender;
  final dynamic address;
  final dynamic countryCode;
  final dynamic nationality;
  final dynamic contactNumber;
  final dynamic email;
  final dynamic passportNumber;
  final DateTime? passportExpiryDate;
  final dynamic passportNationality;
  final dynamic isLeadPassenger;
  final dynamic ticketNumber;
  final dynamic issuingCountry;
  final dynamic frequentFlyerAirline;
  final dynamic frequentFlyerNumber;
  final dynamic passportFile;
  final dynamic visaFile;
  final dynamic passengerKey;
  final dynamic passportIssuingDate;
  final dynamic nationalityIso;

  const TravelerEntities({
    this.id,
    this.flightBookingId,
    this.title,
    this.firstName,
    this.lastName,
    this.type,
    this.dateOfBirth,
    this.gender,
    this.address,
    this.countryCode,
    this.nationality,
    this.contactNumber,
    this.email,
    this.passportNumber,
    this.passportExpiryDate,
    this.passportNationality,
    this.isLeadPassenger,
    this.ticketNumber,
    this.issuingCountry,
    this.frequentFlyerAirline,
    this.frequentFlyerNumber,
    this.passportFile,
    this.visaFile,
    this.passengerKey,
    this.passportIssuingDate,
    this.nationalityIso,
  });

  @override
  List<Object?> get props => [
    id,
    flightBookingId,
    title,
    firstName,
    lastName,
    type,
    dateOfBirth,
    gender,
    address,
    countryCode,
    nationality,
    contactNumber,
    email,
    passportNumber,
    passportExpiryDate,
    passportNationality,
    isLeadPassenger,
    ticketNumber,
    issuingCountry,
    frequentFlyerAirline,
    frequentFlyerNumber,
    passportFile,
    visaFile,
    passengerKey,
    passportIssuingDate,
    nationalityIso,
  ];
}

class VendorPriceEntities extends Equatable {
  final dynamic baseFare;
  final dynamic tax;
  final dynamic charge;
  final dynamic discount;
  final dynamic grossFare;
  final dynamic netFare;

  const VendorPriceEntities({this.baseFare, this.tax, this.charge, this.discount, this.grossFare, this.netFare});

  @override
  List<Object?> get props => [baseFare, tax, charge, discount, grossFare, netFare];
}
