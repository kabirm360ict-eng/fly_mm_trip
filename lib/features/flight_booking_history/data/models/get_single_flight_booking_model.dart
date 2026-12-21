import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/get_single_flight_booking_entities.dart';
part 'get_single_flight_booking_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetSingleFlightBookingModel {
  final bool? success;
  final dynamic message;
  final GetSingleFlightBookingDataModel? data;

  const GetSingleFlightBookingModel({this.success, this.message, this.data});

  factory GetSingleFlightBookingModel.fromJson(Map<String, dynamic> json) => _$GetSingleFlightBookingModelFromJson(json);

  Map<String, dynamic> toJson() => _$GetSingleFlightBookingModelToJson(this);

  GetSingleFlightBookingEntities toEntity() => GetSingleFlightBookingEntities(success: success, message: message, data: data?.toEntity());
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetSingleFlightBookingDataModel {
  final dynamic id;
  @JsonKey(name: 'created_by')
  final dynamic createdBy;
  @JsonKey(name: 'user_id')
  final dynamic userId;
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  @JsonKey(name: 'last_name')
  final dynamic lastName;
  final dynamic email;
  @JsonKey(name: 'phone_number')
  final dynamic phoneNumber;
  @JsonKey(name: 'pnr_code')
  final dynamic pnrCode;
  @JsonKey(name: 'total_passenger')
  final dynamic totalPassenger;
  final dynamic status;
  @JsonKey(name: 'booking_status')
  final dynamic bookingStatus;
  @JsonKey(name: 'base_fare')
  final dynamic baseFare;
  @JsonKey(name: 'total_tax')
  final dynamic totalTax;
  @JsonKey(name: 'payable_amount')
  final dynamic payableAmount;
  final dynamic ait;
  final dynamic discount;
  @JsonKey(name: 'journey_type')
  final dynamic journeyType;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'convenience_fee')
  final dynamic convenienceFee;
  final dynamic api;
  final dynamic route;
  @JsonKey(name: 'last_time')
  final dynamic lastTime;
  @JsonKey(name: 'booking_ref')
  final dynamic bookingRef;
  @JsonKey(name: 'airline_pnr')
  final dynamic airlinePnr;
  @JsonKey(name: 'vendor_price')
  final VendorPriceModel? vendorPrice;
  final dynamic due;
  @JsonKey(name: 'invoice_id')
  final dynamic invoiceId;
  @JsonKey(name: 'invoice_number')
  final dynamic invoiceNumber;
  @JsonKey(name: 'payment_method')
  final dynamic paymentMethod;
  @JsonKey(name: 'paid_amount')
  final dynamic paidAmount;
  @JsonKey(name: 'api_booking_ref')
  final dynamic apiBookingRef;
  @JsonKey(name: 'ticket_issued_on')
  final dynamic ticketIssuedOn;
  @JsonKey(name: 'api_raw_data')
  final dynamic apiRawData;
  @JsonKey(name: 'parent_booking_id')
  final dynamic parentBookingId;
  @JsonKey(name: 'parent_booking_ref')
  final dynamic parentBookingRef;
  final List<SegmentModel>? segment;
  final List<TravelerModel>? traveler;
  final List<dynamic>? ssr;

  const GetSingleFlightBookingDataModel({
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

  factory GetSingleFlightBookingDataModel.fromJson(Map<String, dynamic> json) => _$GetSingleFlightBookingDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$GetSingleFlightBookingDataModelToJson(this);

  GetSingleFlightBookingDataEntities toEntity() => GetSingleFlightBookingDataEntities(
    id: id,
    createdBy: createdBy,
    userId: userId,
    firstName: firstName,
    lastName: lastName,
    email: email,
    phoneNumber: phoneNumber,
    pnrCode: pnrCode,
    totalPassenger: totalPassenger,
    status: status,
    bookingStatus: bookingStatus,
    baseFare: baseFare,
    totalTax: totalTax,
    payableAmount: payableAmount,
    ait: ait,
    discount: discount,
    journeyType: journeyType,
    createdAt: createdAt,
    convenienceFee: convenienceFee,
    api: api,
    route: route,
    lastTime: lastTime,
    bookingRef: bookingRef,
    airlinePnr: airlinePnr,
    vendorPrice: vendorPrice?.toEntity(),
    due: due,
    invoiceId: invoiceId,
    invoiceNumber: invoiceNumber,
    paymentMethod: paymentMethod,
    paidAmount: paidAmount,
    apiBookingRef: apiBookingRef,
    ticketIssuedOn: ticketIssuedOn,
    apiRawData: apiRawData,
    parentBookingId: parentBookingId,
    parentBookingRef: parentBookingRef,
    segment: segment?.map((e) => e.toEntity()).toList(),
    traveler: traveler?.map((e) => e.toEntity()).toList(),
    ssr: ssr,
  );
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SegmentModel {
  final dynamic id;
  @JsonKey(name: 'flight_booking_id')
  final dynamic flightBookingId;
  @JsonKey(name: 'flight_number')
  final dynamic flightNumber;
  final dynamic airline;
  @JsonKey(name: 'airline_code')
  final dynamic airlineCode;
  @JsonKey(name: 'airline_logo')
  final dynamic airlineLogo;
  final dynamic origin;
  final dynamic destination;
  @JsonKey(name: 'class')
  final dynamic segmentClass;
  final dynamic baggage;
  @JsonKey(name: 'departure_date')
  final DateTime? departureDate;
  @JsonKey(name: 'arrival_date')
  final DateTime? arrivalDate;
  @JsonKey(name: 'departure_time')
  final dynamic departureTime;
  @JsonKey(name: 'arrival_time')
  final dynamic arrivalTime;
  final dynamic aircraft;
  final dynamic duration;
  @JsonKey(name: 'departure_terminal')
  final dynamic departureTerminal;
  @JsonKey(name: 'arrival_terminal')
  final dynamic arrivalTerminal;
  @JsonKey(name: 'segment_key')
  final dynamic segmentKey;

  const SegmentModel({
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

  factory SegmentModel.fromJson(Map<String, dynamic> json) => _$SegmentModelFromJson(json);

  Map<String, dynamic> toJson() => _$SegmentModelToJson(this);

  SegmentEntities toEntity() => SegmentEntities(
    id: id,
    flightBookingId: flightBookingId,
    flightNumber: flightNumber,
    airline: airline,
    airlineCode: airlineCode,
    airlineLogo: airlineLogo,
    origin: origin,
    destination: destination,
    segmentClass: segmentClass,
    baggage: baggage,
    departureDate: departureDate,
    arrivalDate: arrivalDate,
    departureTime: departureTime,
    arrivalTime: arrivalTime,
    aircraft: aircraft,
    duration: duration,
    departureTerminal: departureTerminal,
    arrivalTerminal: arrivalTerminal,
    segmentKey: segmentKey,
  );
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class TravelerModel {
  final dynamic id;
  @JsonKey(name: 'flight_booking_id')
  final dynamic flightBookingId;
  final dynamic title;
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  @JsonKey(name: 'last_name')
  final dynamic lastName;
  final dynamic type;
  @JsonKey(name: 'date_of_birth')
  final DateTime? dateOfBirth;
  final dynamic gender;
  final dynamic address;
  @JsonKey(name: 'country_code')
  final dynamic countryCode;
  final dynamic nationality;
  @JsonKey(name: 'contact_number')
  final dynamic contactNumber;
  final dynamic email;
  @JsonKey(name: 'passport_number')
  final dynamic passportNumber;
  @JsonKey(name: 'passport_expiry_date')
  final DateTime? passportExpiryDate;
  @JsonKey(name: 'passport_nationality')
  final dynamic passportNationality;
  @JsonKey(name: 'is_lead_passenger')
  final dynamic isLeadPassenger;
  @JsonKey(name: 'ticket_number')
  final dynamic ticketNumber;
  @JsonKey(name: 'issuing_country')
  final dynamic issuingCountry;
  @JsonKey(name: 'frequent_flyer_airline')
  final dynamic frequentFlyerAirline;
  @JsonKey(name: 'frequent_flyer_number')
  final dynamic frequentFlyerNumber;
  @JsonKey(name: 'passport_file')
  final dynamic passportFile;
  @JsonKey(name: 'visa_file')
  final dynamic visaFile;
  @JsonKey(name: 'passenger_key')
  final dynamic passengerKey;
  @JsonKey(name: 'passport_issuing_date')
  final dynamic passportIssuingDate;
  @JsonKey(name: 'nationality_iso')
  final dynamic nationalityIso;

  const TravelerModel({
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

  factory TravelerModel.fromJson(Map<String, dynamic> json) => _$TravelerModelFromJson(json);

  Map<String, dynamic> toJson() => _$TravelerModelToJson(this);

  TravelerEntities toEntity() => TravelerEntities(
    id: id,
    flightBookingId: flightBookingId,
    title: title,
    firstName: firstName,
    lastName: lastName,
    type: type,
    dateOfBirth: dateOfBirth,
    gender: gender,
    address: address,
    countryCode: countryCode,
    nationality: nationality,
    contactNumber: contactNumber,
    email: email,
    passportNumber: passportNumber,
    passportExpiryDate: passportExpiryDate,
    passportNationality: passportNationality,
    isLeadPassenger: isLeadPassenger,
    ticketNumber: ticketNumber,
    issuingCountry: issuingCountry,
    frequentFlyerAirline: frequentFlyerAirline,
    frequentFlyerNumber: frequentFlyerNumber,
    passportFile: passportFile,
    visaFile: visaFile,
    passengerKey: passengerKey,
    passportIssuingDate: passportIssuingDate,
    nationalityIso: nationalityIso,
  );
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class VendorPriceModel {
  @JsonKey(name: 'base_fare')
  final dynamic baseFare;
  final dynamic tax;
  final dynamic charge;
  final dynamic discount;
  @JsonKey(name: 'gross_fare')
  final dynamic grossFare;
  @JsonKey(name: 'net_fare')
  final dynamic netFare;

  const VendorPriceModel({this.baseFare, this.tax, this.charge, this.discount, this.grossFare, this.netFare});

  factory VendorPriceModel.fromJson(Map<String, dynamic> json) => _$VendorPriceModelFromJson(json);

  Map<String, dynamic> toJson() => _$VendorPriceModelToJson(this);

  VendorPriceEntities toEntity() =>
      VendorPriceEntities(baseFare: baseFare, tax: tax, charge: charge, discount: discount, grossFare: grossFare, netFare: netFare);
}
