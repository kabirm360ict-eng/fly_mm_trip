// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flight_search_sse_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FlightSearchSseResponseModel _$FlightSearchSseResponseModelFromJson(
  Map<String, dynamic> json,
) => FlightSearchSseResponseModel(
  searchId: json['search_id'],
  flightId: json['flight_id'],
  apiSearchId: json['api_search_id'],
  bookingBlock: json['booking_block'] as bool?,
  partialPayment: json['partial_payment'] == null
      ? null
      : PartialPaymentModel.fromJson(
          json['partial_payment'] as Map<String, dynamic>,
        ),
  directTicketIssue: json['direct_ticket_issue'] as bool?,
  priceChanged: json['price_changed'] as bool?,
  domesticFlight: json['domestic_flight'] as bool?,
  journeyType: json['journey_type'],
  api: json['api'],
  fare: json['fare'] == null
      ? null
      : FlightSearchSseResponseFareModel.fromJson(
          json['fare'] as Map<String, dynamic>,
        ),
  refundable: json['refundable'] as bool?,
  carrierCode: json['carrier_code'],
  carrierName: json['carrier_name'],
  carrierLogo: json['carrier_logo'],
  ticketLastDate: _dateTimeFromJson(json['ticket_last_date']),
  ticketLastTime: json['ticket_last_time'],
  flights: (json['flights'] as List<dynamic>?)
      ?.map((e) => FlightModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  passengers: (json['passengers'] as List<dynamic>?)
      ?.map(
        (e) => FlightSearchSseResponsePassengerModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
  availability: (json['availability'] as List<dynamic>?)
      ?.map((e) => AvailabilityModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  legDescription: (json['leg_description'] as List<dynamic>?)
      ?.map((e) => LegDescriptionModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$FlightSearchSseResponseModelToJson(
  FlightSearchSseResponseModel instance,
) => <String, dynamic>{
  'search_id': ?instance.searchId,
  'flight_id': ?instance.flightId,
  'api_search_id': ?instance.apiSearchId,
  'booking_block': ?instance.bookingBlock,
  'partial_payment': ?instance.partialPayment?.toJson(),
  'direct_ticket_issue': ?instance.directTicketIssue,
  'price_changed': ?instance.priceChanged,
  'domestic_flight': ?instance.domesticFlight,
  'journey_type': ?instance.journeyType,
  'api': ?instance.api,
  'fare': ?instance.fare?.toJson(),
  'refundable': ?instance.refundable,
  'carrier_code': ?instance.carrierCode,
  'carrier_name': ?instance.carrierName,
  'carrier_logo': ?instance.carrierLogo,
  'ticket_last_date': ?_dateTimeToJson(instance.ticketLastDate),
  'ticket_last_time': ?instance.ticketLastTime,
  'flights': ?instance.flights?.map((e) => e.toJson()).toList(),
  'passengers': ?instance.passengers?.map((e) => e.toJson()).toList(),
  'availability': ?instance.availability?.map((e) => e.toJson()).toList(),
  'leg_description': ?instance.legDescription?.map((e) => e.toJson()).toList(),
};

AvailabilityModel _$AvailabilityModelFromJson(Map<String, dynamic> json) =>
    AvailabilityModel(
      fromAirport: json['from_airport'],
      toAirport: json['to_airport'],
      segments: (json['segments'] as List<dynamic>?)
          ?.map((e) => SegmentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AvailabilityModelToJson(AvailabilityModel instance) =>
    <String, dynamic>{
      'from_airport': ?instance.fromAirport,
      'to_airport': ?instance.toAirport,
      'segments': ?instance.segments?.map((e) => e.toJson()).toList(),
    };

SegmentModel _$SegmentModelFromJson(Map<String, dynamic> json) => SegmentModel(
  name: json['name'],
  passenger: (json['passenger'] as List<dynamic>?)
      ?.map((e) => SegmentPassengerModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$SegmentModelToJson(SegmentModel instance) =>
    <String, dynamic>{
      'name': ?instance.name,
      'passenger': ?instance.passenger?.map((e) => e.toJson()).toList(),
    };

SegmentPassengerModel _$SegmentPassengerModelFromJson(
  Map<String, dynamic> json,
) => SegmentPassengerModel(
  type: json['type'],
  count: json['count'],
  mealType: json['meal_type'],
  mealCode: json['meal_code'],
  cabinCode: json['cabin_code'],
  cabdynamicype: json['cabin_type'],
  bookingCode: json['booking_code'],
  availableSeat: json['available_seat'],
  availableBreak: json['available_break'] as bool?,
  availableFareBreak: json['available_fare_break'] as bool?,
  baggageInfo: json['baggage_info'],
);

Map<String, dynamic> _$SegmentPassengerModelToJson(
  SegmentPassengerModel instance,
) => <String, dynamic>{
  'type': ?instance.type,
  'count': ?instance.count,
  'meal_type': ?instance.mealType,
  'meal_code': ?instance.mealCode,
  'cabin_code': ?instance.cabinCode,
  'cabin_type': ?instance.cabdynamicype,
  'booking_code': ?instance.bookingCode,
  'available_seat': ?instance.availableSeat,
  'available_break': ?instance.availableBreak,
  'available_fare_break': ?instance.availableFareBreak,
  'baggage_info': ?instance.baggageInfo,
};

FlightSearchSseResponseFareModel _$FlightSearchSseResponseFareModelFromJson(
  Map<String, dynamic> json,
) => FlightSearchSseResponseFareModel(
  baseFare: json['base_fare'],
  totalTax: json['total_tax'],
  ait: json['ait'],
  discount: json['discount'],
  markup: json['markup'] == null
      ? null
      : MarkupModel.fromJson(json['markup'] as Map<String, dynamic>),
  payable: json['payable'],
  taxFare: _taxFareFromJson(json['tax_fare']),
  vendorPrice: json['vendor_price'] == null
      ? null
      : VendorPriceModel.fromJson(json['vendor_price'] as Map<String, dynamic>),
);

Map<String, dynamic> _$FlightSearchSseResponseFareModelToJson(
  FlightSearchSseResponseFareModel instance,
) => <String, dynamic>{
  'base_fare': ?instance.baseFare,
  'total_tax': ?instance.totalTax,
  'ait': ?instance.ait,
  'discount': ?instance.discount,
  'markup': ?instance.markup?.toJson(),
  'payable': ?instance.payable,
  'tax_fare': ?_taxFareToJson(instance.taxFare),
  'vendor_price': ?instance.vendorPrice?.toJson(),
};

MarkupModel _$MarkupModelFromJson(Map<String, dynamic> json) =>
    MarkupModel(baseFare: json['base_fare'], markup: json['markup']);

Map<String, dynamic> _$MarkupModelToJson(MarkupModel instance) =>
    <String, dynamic>{
      'base_fare': ?instance.baseFare,
      'markup': ?instance.markup,
    };

TaxFareModel _$TaxFareModelFromJson(Map<String, dynamic> json) =>
    TaxFareModel(code: json['code'], amount: json['amount']);

Map<String, dynamic> _$TaxFareModelToJson(TaxFareModel instance) =>
    <String, dynamic>{'code': ?instance.code, 'amount': ?instance.amount};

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

FlightModel _$FlightModelFromJson(Map<String, dynamic> json) => FlightModel(
  id: json['id'],
  stoppage: json['stoppage'],
  elapsedTime: json['elapsed_time'],
  layoverTime: json['layover_time'] as List<dynamic>?,
  options: (json['options'] as List<dynamic>?)
      ?.map((e) => OptionModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$FlightModelToJson(FlightModel instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'stoppage': ?instance.stoppage,
      'elapsed_time': ?instance.elapsedTime,
      'layover_time': ?instance.layoverTime,
      'options': ?instance.options?.map((e) => e.toJson()).toList(),
    };

OptionModel _$OptionModelFromJson(Map<String, dynamic> json) => OptionModel(
  id: json['id'],
  elapsedTime: json['elapsedTime'],
  stopCount: json['stopCount'],
  totalMilesFlown: json['total_miles_flown'],
  departure: json['departure'] == null
      ? null
      : ArrivalModel.fromJson(json['departure'] as Map<String, dynamic>),
  arrival: json['arrival'] == null
      ? null
      : ArrivalModel.fromJson(json['arrival'] as Map<String, dynamic>),
  carrier: json['carrier'] == null
      ? null
      : CarrierModel.fromJson(json['carrier'] as Map<String, dynamic>),
);

Map<String, dynamic> _$OptionModelToJson(OptionModel instance) =>
    <String, dynamic>{
      'id': ?instance.id,
      'elapsedTime': ?instance.elapsedTime,
      'stopCount': ?instance.stopCount,
      'total_miles_flown': ?instance.totalMilesFlown,
      'departure': ?instance.departure?.toJson(),
      'arrival': ?instance.arrival?.toJson(),
      'carrier': ?instance.carrier?.toJson(),
    };

ArrivalModel _$ArrivalModelFromJson(Map<String, dynamic> json) => ArrivalModel(
  airport: json['airport'],
  city: json['city'],
  airportCode: json['airport_code'],
  cityCode: json['city_code'],
  country: json['country'],
  time: json['time'],
  date: _dateTimeFromJson(json['date']),
  terminal: json['terminal'],
);

Map<String, dynamic> _$ArrivalModelToJson(ArrivalModel instance) =>
    <String, dynamic>{
      'airport': ?instance.airport,
      'city': ?instance.city,
      'airport_code': ?instance.airportCode,
      'city_code': ?instance.cityCode,
      'country': ?instance.country,
      'time': ?instance.time,
      'date': ?_dateTimeToJson(instance.date),
      'terminal': ?instance.terminal,
    };

CarrierModel _$CarrierModelFromJson(Map<String, dynamic> json) => CarrierModel(
  carrierMarketingCode: json['carrier_marketing_code'],
  carrierMarketingAirline: json['carrier_marketing_airline'],
  carrierMarketingLogo: json['carrier_marketing_logo'],
  carrierMarketingFlightNumber: json['carrier_marketing_flight_number'],
  carrierOperatingCode: json['carrier_operating_code'],
  carrierOperatingAirline: json['carrier_operating_airline'],
  carrierOperatingLogo: json['carrier_operating_logo'],
  carrierOperatingFlightNumber: json['carrier_operating_flight_number'],
  carrierAircraftCode: json['carrier_aircraft_code'],
  carrierAircraftName: json['carrier_aircraft_name'],
);

Map<String, dynamic> _$CarrierModelToJson(CarrierModel instance) =>
    <String, dynamic>{
      'carrier_marketing_code': ?instance.carrierMarketingCode,
      'carrier_marketing_airline': ?instance.carrierMarketingAirline,
      'carrier_marketing_logo': ?instance.carrierMarketingLogo,
      'carrier_marketing_flight_number': ?instance.carrierMarketingFlightNumber,
      'carrier_operating_code': ?instance.carrierOperatingCode,
      'carrier_operating_airline': ?instance.carrierOperatingAirline,
      'carrier_operating_logo': ?instance.carrierOperatingLogo,
      'carrier_operating_flight_number': ?instance.carrierOperatingFlightNumber,
      'carrier_aircraft_code': ?instance.carrierAircraftCode,
      'carrier_aircraft_name': ?instance.carrierAircraftName,
    };

PartialPaymentModel _$PartialPaymentModelFromJson(Map<String, dynamic> json) =>
    PartialPaymentModel(
      partialPayment: json['partial_payment'] as bool?,
      paymentPercentage: json['payment_percentage'],
      travelDateFromNow: json['travel_date_from_now'],
      note: json['note'],
    );

Map<String, dynamic> _$PartialPaymentModelToJson(
  PartialPaymentModel instance,
) => <String, dynamic>{
  'partial_payment': ?instance.partialPayment,
  'payment_percentage': ?instance.paymentPercentage,
  'travel_date_from_now': ?instance.travelDateFromNow,
  'note': ?instance.note,
};

FlightSearchSseResponsePassengerModel
_$FlightSearchSseResponsePassengerModelFromJson(Map<String, dynamic> json) =>
    FlightSearchSseResponsePassengerModel(
      type: json['type'],
      number: json['number'],
      fare: json['fare'] == null
          ? null
          : PassengerFareModel.fromJson(json['fare'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FlightSearchSseResponsePassengerModelToJson(
  FlightSearchSseResponsePassengerModel instance,
) => <String, dynamic>{
  'type': ?instance.type,
  'number': ?instance.number,
  'fare': ?instance.fare?.toJson(),
};

PassengerFareModel _$PassengerFareModelFromJson(Map<String, dynamic> json) =>
    PassengerFareModel(
      tax: json['tax'],
      baseFare: json['base_fare'],
      totalFare: json['total_fare'],
      ait: json['ait'],
      discount: json['discount'],
    );

Map<String, dynamic> _$PassengerFareModelToJson(PassengerFareModel instance) =>
    <String, dynamic>{
      'tax': ?instance.tax,
      'base_fare': ?instance.baseFare,
      'total_fare': ?instance.totalFare,
      'ait': ?instance.ait,
      'discount': ?instance.discount,
    };

LegDescriptionModel _$LegDescriptionModelFromJson(Map<String, dynamic> json) =>
    LegDescriptionModel(
      departureDate: json['departureDate'],
      departureLocation: json['departureLocation'],
      arrivalLocation: json['arrivalLocation'],
    );

Map<String, dynamic> _$LegDescriptionModelToJson(
  LegDescriptionModel instance,
) => <String, dynamic>{
  'departureDate': ?instance.departureDate,
  'departureLocation': ?instance.departureLocation,
  'arrivalLocation': ?instance.arrivalLocation,
};
