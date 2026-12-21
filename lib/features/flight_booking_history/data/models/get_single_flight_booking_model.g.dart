// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_single_flight_booking_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GetSingleFlightBookingModel _$GetSingleFlightBookingModelFromJson(
  Map<String, dynamic> json,
) => GetSingleFlightBookingModel(
  success: json['success'] as bool?,
  message: json['message'],
  data: json['data'] == null
      ? null
      : GetSingleFlightBookingDataModel.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GetSingleFlightBookingModelToJson(
  GetSingleFlightBookingModel instance,
) => <String, dynamic>{
  'success': ?instance.success,
  'message': ?instance.message,
  'data': ?instance.data?.toJson(),
};

GetSingleFlightBookingDataModel _$GetSingleFlightBookingDataModelFromJson(
  Map<String, dynamic> json,
) => GetSingleFlightBookingDataModel(
  id: json['id'],
  createdBy: json['created_by'],
  userId: json['user_id'],
  firstName: json['first_name'],
  lastName: json['last_name'],
  email: json['email'],
  phoneNumber: json['phone_number'],
  pnrCode: json['pnr_code'],
  totalPassenger: json['total_passenger'],
  status: json['status'],
  bookingStatus: json['booking_status'],
  baseFare: json['base_fare'],
  totalTax: json['total_tax'],
  payableAmount: json['payable_amount'],
  ait: json['ait'],
  discount: json['discount'],
  journeyType: json['journey_type'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  convenienceFee: json['convenience_fee'],
  api: json['api'],
  route: json['route'],
  lastTime: json['last_time'],
  bookingRef: json['booking_ref'],
  airlinePnr: json['airline_pnr'],
  vendorPrice: json['vendor_price'] == null
      ? null
      : VendorPriceModel.fromJson(json['vendor_price'] as Map<String, dynamic>),
  due: json['due'],
  invoiceId: json['invoice_id'],
  invoiceNumber: json['invoice_number'],
  paymentMethod: json['payment_method'],
  paidAmount: json['paid_amount'],
  apiBookingRef: json['api_booking_ref'],
  ticketIssuedOn: json['ticket_issued_on'],
  apiRawData: json['api_raw_data'],
  parentBookingId: json['parent_booking_id'],
  parentBookingRef: json['parent_booking_ref'],
  segment: (json['segment'] as List<dynamic>?)
      ?.map((e) => SegmentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  traveler: (json['traveler'] as List<dynamic>?)
      ?.map((e) => TravelerModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  ssr: json['ssr'] as List<dynamic>?,
);

Map<String, dynamic> _$GetSingleFlightBookingDataModelToJson(
  GetSingleFlightBookingDataModel instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'created_by': ?instance.createdBy,
  'user_id': ?instance.userId,
  'first_name': ?instance.firstName,
  'last_name': ?instance.lastName,
  'email': ?instance.email,
  'phone_number': ?instance.phoneNumber,
  'pnr_code': ?instance.pnrCode,
  'total_passenger': ?instance.totalPassenger,
  'status': ?instance.status,
  'booking_status': ?instance.bookingStatus,
  'base_fare': ?instance.baseFare,
  'total_tax': ?instance.totalTax,
  'payable_amount': ?instance.payableAmount,
  'ait': ?instance.ait,
  'discount': ?instance.discount,
  'journey_type': ?instance.journeyType,
  'created_at': ?instance.createdAt?.toIso8601String(),
  'convenience_fee': ?instance.convenienceFee,
  'api': ?instance.api,
  'route': ?instance.route,
  'last_time': ?instance.lastTime,
  'booking_ref': ?instance.bookingRef,
  'airline_pnr': ?instance.airlinePnr,
  'vendor_price': ?instance.vendorPrice?.toJson(),
  'due': ?instance.due,
  'invoice_id': ?instance.invoiceId,
  'invoice_number': ?instance.invoiceNumber,
  'payment_method': ?instance.paymentMethod,
  'paid_amount': ?instance.paidAmount,
  'api_booking_ref': ?instance.apiBookingRef,
  'ticket_issued_on': ?instance.ticketIssuedOn,
  'api_raw_data': ?instance.apiRawData,
  'parent_booking_id': ?instance.parentBookingId,
  'parent_booking_ref': ?instance.parentBookingRef,
  'segment': ?instance.segment?.map((e) => e.toJson()).toList(),
  'traveler': ?instance.traveler?.map((e) => e.toJson()).toList(),
  'ssr': ?instance.ssr,
};

SegmentModel _$SegmentModelFromJson(Map<String, dynamic> json) => SegmentModel(
  id: json['id'],
  flightBookingId: json['flight_booking_id'],
  flightNumber: json['flight_number'],
  airline: json['airline'],
  airlineCode: json['airline_code'],
  airlineLogo: json['airline_logo'],
  origin: json['origin'],
  destination: json['destination'],
  segmentClass: json['class'],
  baggage: json['baggage'],
  departureDate: json['departure_date'] == null
      ? null
      : DateTime.parse(json['departure_date'] as String),
  arrivalDate: json['arrival_date'] == null
      ? null
      : DateTime.parse(json['arrival_date'] as String),
  departureTime: json['departure_time'],
  arrivalTime: json['arrival_time'],
  aircraft: json['aircraft'],
  duration: json['duration'],
  departureTerminal: json['departure_terminal'],
  arrivalTerminal: json['arrival_terminal'],
  segmentKey: json['segment_key'],
);

Map<String, dynamic> _$SegmentModelToJson(SegmentModel instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'flight_booking_id': ?instance.flightBookingId,
      'flight_number': ?instance.flightNumber,
      'airline': ?instance.airline,
      'airline_code': ?instance.airlineCode,
      'airline_logo': ?instance.airlineLogo,
      'origin': ?instance.origin,
      'destination': ?instance.destination,
      'class': ?instance.segmentClass,
      'baggage': ?instance.baggage,
      'departure_date': ?instance.departureDate?.toIso8601String(),
      'arrival_date': ?instance.arrivalDate?.toIso8601String(),
      'departure_time': ?instance.departureTime,
      'arrival_time': ?instance.arrivalTime,
      'aircraft': ?instance.aircraft,
      'duration': ?instance.duration,
      'departure_terminal': ?instance.departureTerminal,
      'arrival_terminal': ?instance.arrivalTerminal,
      'segment_key': ?instance.segmentKey,
    };

TravelerModel _$TravelerModelFromJson(Map<String, dynamic> json) =>
    TravelerModel(
      id: json['id'],
      flightBookingId: json['flight_booking_id'],
      title: json['title'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      type: json['type'],
      dateOfBirth: json['date_of_birth'] == null
          ? null
          : DateTime.parse(json['date_of_birth'] as String),
      gender: json['gender'],
      address: json['address'],
      countryCode: json['country_code'],
      nationality: json['nationality'],
      contactNumber: json['contact_number'],
      email: json['email'],
      passportNumber: json['passport_number'],
      passportExpiryDate: json['passport_expiry_date'] == null
          ? null
          : DateTime.parse(json['passport_expiry_date'] as String),
      passportNationality: json['passport_nationality'],
      isLeadPassenger: json['is_lead_passenger'],
      ticketNumber: json['ticket_number'],
      issuingCountry: json['issuing_country'],
      frequentFlyerAirline: json['frequent_flyer_airline'],
      frequentFlyerNumber: json['frequent_flyer_number'],
      passportFile: json['passport_file'],
      visaFile: json['visa_file'],
      passengerKey: json['passenger_key'],
      passportIssuingDate: json['passport_issuing_date'],
      nationalityIso: json['nationality_iso'],
    );

Map<String, dynamic> _$TravelerModelToJson(TravelerModel instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'flight_booking_id': ?instance.flightBookingId,
      'title': ?instance.title,
      'first_name': ?instance.firstName,
      'last_name': ?instance.lastName,
      'type': ?instance.type,
      'date_of_birth': ?instance.dateOfBirth?.toIso8601String(),
      'gender': ?instance.gender,
      'address': ?instance.address,
      'country_code': ?instance.countryCode,
      'nationality': ?instance.nationality,
      'contact_number': ?instance.contactNumber,
      'email': ?instance.email,
      'passport_number': ?instance.passportNumber,
      'passport_expiry_date': ?instance.passportExpiryDate?.toIso8601String(),
      'passport_nationality': ?instance.passportNationality,
      'is_lead_passenger': ?instance.isLeadPassenger,
      'ticket_number': ?instance.ticketNumber,
      'issuing_country': ?instance.issuingCountry,
      'frequent_flyer_airline': ?instance.frequentFlyerAirline,
      'frequent_flyer_number': ?instance.frequentFlyerNumber,
      'passport_file': ?instance.passportFile,
      'visa_file': ?instance.visaFile,
      'passenger_key': ?instance.passengerKey,
      'passport_issuing_date': ?instance.passportIssuingDate,
      'nationality_iso': ?instance.nationalityIso,
    };

VendorPriceModel _$VendorPriceModelFromJson(Map<String, dynamic> json) =>
    VendorPriceModel(
      baseFare: json['base_fare'],
      tax: json['tax'],
      charge: json['charge'],
      discount: json['discount'],
      grossFare: json['gross_fare'],
      netFare: json['net_fare'],
    );

Map<String, dynamic> _$VendorPriceModelToJson(VendorPriceModel instance) =>
    <String, dynamic>{
      'base_fare': ?instance.baseFare,
      'tax': ?instance.tax,
      'charge': ?instance.charge,
      'discount': ?instance.discount,
      'gross_fare': ?instance.grossFare,
      'net_fare': ?instance.netFare,
    };
