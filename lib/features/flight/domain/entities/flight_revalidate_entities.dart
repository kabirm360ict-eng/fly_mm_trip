import 'package:equatable/equatable.dart';

class FlightRevalidateEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final FlightRevalidateDataEntities? data;

  const FlightRevalidateEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class FlightRevalidateDataEntities extends Equatable {
  final dynamic flightId;
  final dynamic apiSearchId;
  final bool? bookingBlock;
  final PartialPaymentEntities? partialPayment;
  final bool? directTicketIssue;
  final bool? priceChanged;
  final bool? domesticFlight;
  final dynamic journeyType;
  final dynamic api;
  final DataFareEntities? fare;
  final bool? refundable;
  final dynamic carrierCode;
  final dynamic carrierName;
  final dynamic carrierLogo;
  final DateTime? ticketLastDate;
  final dynamic ticketLastTime;
  final List<FlightEntities>? flights;
  final List<DataPassengerEntities>? passengers;
  final List<AvailabilityEntities>? availability;
  final List<LegDescriptionEntities>? legDescription;

  const FlightRevalidateDataEntities({
    this.flightId,
    this.apiSearchId,
    this.bookingBlock,
    this.partialPayment,
    this.directTicketIssue,
    this.priceChanged,
    this.domesticFlight,
    this.journeyType,
    this.api,
    this.fare,
    this.refundable,
    this.carrierCode,
    this.carrierName,
    this.carrierLogo,
    this.ticketLastDate,
    this.ticketLastTime,
    this.flights,
    this.passengers,
    this.availability,
    this.legDescription,
  });

  @override
  List<Object?> get props => [
    flightId,
    apiSearchId,
    bookingBlock,
    partialPayment,
    directTicketIssue,
    priceChanged,
    domesticFlight,
    journeyType,
    api,
    fare,
    refundable,
    carrierCode,
    carrierName,
    carrierLogo,
    ticketLastDate,
    ticketLastTime,
    flights,
    passengers,
    availability,
    legDescription,
  ];
}

class AvailabilityEntities extends Equatable {
  final dynamic fromAirport;
  final dynamic toAirport;
  final List<SegmentEntities>? segments;

  const AvailabilityEntities({this.fromAirport, this.toAirport, this.segments});

  @override
  List<Object?> get props => [fromAirport, toAirport, segments];
}

class SegmentEntities extends Equatable {
  final dynamic name;
  final List<SegmentPassengerEntities>? passenger;

  const SegmentEntities({this.name, this.passenger});

  @override
  List<Object?> get props => [name, passenger];
}

class SegmentPassengerEntities extends Equatable {
  final dynamic type;
  final dynamic count;
  final dynamic mealType;
  final dynamic mealCode;
  final dynamic cabinCode;
  final dynamic cabinType;
  final dynamic bookingCode;
  final dynamic availableSeat;
  final bool? availableBreak;
  final bool? availableFareBreak;
  final dynamic baggageInfo;

  const SegmentPassengerEntities({
    this.type,
    this.count,
    this.mealType,
    this.mealCode,
    this.cabinCode,
    this.cabinType,
    this.bookingCode,
    this.availableSeat,
    this.availableBreak,
    this.availableFareBreak,
    this.baggageInfo,
  });

  @override
  List<Object?> get props => [
    type,
    count,
    mealType,
    mealCode,
    cabinCode,
    cabinType,
    bookingCode,
    availableSeat,
    availableBreak,
    availableFareBreak,
    baggageInfo,
  ];
}

class DataFareEntities extends Equatable {
  final double? baseFare;
  final dynamic totalTax;
  final dynamic ait;
  final dynamic discount;
  final MarkupEntities? markup;
  final double? payable;
  final List<List<TaxFareEntities>>? taxFare;
  final VendorPriceEntities? vendorPrice;

  const DataFareEntities({
    this.baseFare,
    this.totalTax,
    this.ait,
    this.discount,
    this.markup,
    this.payable,
    this.taxFare,
    this.vendorPrice,
  });

  @override
  List<Object?> get props => [
    baseFare,
    totalTax,
    ait,
    discount,
    markup,
    payable,
    taxFare,
    vendorPrice,
  ];
}

class MarkupEntities extends Equatable {
  final dynamic baseFare;
  final double? markup;

  const MarkupEntities({this.baseFare, this.markup});

  @override
  List<Object?> get props => [baseFare, markup];
}

class TaxFareEntities extends Equatable {
  final dynamic code;
  final dynamic amount;

  const TaxFareEntities({this.code, this.amount});

  @override
  List<Object?> get props => [code, amount];
}

class VendorPriceEntities extends Equatable {
  final dynamic baseFare;
  final dynamic tax;
  final dynamic charge;
  final dynamic discount;
  final dynamic grossFare;
  final dynamic netFare;

  const VendorPriceEntities({
    this.baseFare,
    this.tax,
    this.charge,
    this.discount,
    this.grossFare,
    this.netFare,
  });

  @override
  List<Object?> get props => [
    baseFare,
    tax,
    charge,
    discount,
    grossFare,
    netFare,
  ];
}

class FlightEntities extends Equatable {
  final dynamic id;
  final dynamic stoppage;
  final dynamic elapsedTime;
  final List<dynamic>? layoverTime;
  final List<OptionEntities>? options;

  const FlightEntities({
    this.id,
    this.stoppage,
    this.elapsedTime,
    this.layoverTime,
    this.options,
  });

  @override
  List<Object?> get props => [id, stoppage, elapsedTime, layoverTime, options];
}

class OptionEntities extends Equatable {
  final dynamic id;
  final dynamic elapsedTime;
  final dynamic stopCount;
  final dynamic totalMilesFlown;
  final ArrivalEntities? departure;
  final ArrivalEntities? arrival;
  final CarrierEntities? carrier;

  const OptionEntities({
    this.id,
    this.elapsedTime,
    this.stopCount,
    this.totalMilesFlown,
    this.departure,
    this.arrival,
    this.carrier,
  });

  @override
  List<Object?> get props => [
    id,
    elapsedTime,
    stopCount,
    totalMilesFlown,
    departure,
    arrival,
    carrier,
  ];
}

class ArrivalEntities extends Equatable {
  final dynamic airport;
  final dynamic city;
  final dynamic airportCode;
  final dynamic cityCode;
  final dynamic country;
  final dynamic time;
  final DateTime? date;
  final dynamic terminal;

  const ArrivalEntities({
    this.airport,
    this.city,
    this.airportCode,
    this.cityCode,
    this.country,
    this.time,
    this.date,
    this.terminal,
  });

  @override
  List<Object?> get props => [
    airport,
    city,
    airportCode,
    cityCode,
    country,
    time,
    date,
    terminal,
  ];
}

class CarrierEntities extends Equatable {
  final dynamic carrierMarketingCode;
  final dynamic carrierMarketingAirline;
  final dynamic carrierMarketingLogo;
  final dynamic carrierMarketingFlightNumber;
  final dynamic carrierOperatingCode;
  final dynamic carrierOperatingAirline;
  final dynamic carrierOperatingLogo;
  final dynamic carrierOperatingFlightNumber;
  final dynamic carrierAircraftCode;
  final dynamic carrierAircraftName;

  const CarrierEntities({
    this.carrierMarketingCode,
    this.carrierMarketingAirline,
    this.carrierMarketingLogo,
    this.carrierMarketingFlightNumber,
    this.carrierOperatingCode,
    this.carrierOperatingAirline,
    this.carrierOperatingLogo,
    this.carrierOperatingFlightNumber,
    this.carrierAircraftCode,
    this.carrierAircraftName,
  });

  @override
  List<Object?> get props => [
    carrierMarketingCode,
    carrierMarketingAirline,
    carrierMarketingLogo,
    carrierMarketingFlightNumber,
    carrierOperatingCode,
    carrierOperatingAirline,
    carrierOperatingLogo,
    carrierOperatingFlightNumber,
    carrierAircraftCode,
    carrierAircraftName,
  ];
}

class LegDescriptionEntities extends Equatable {
  final dynamic departureDate;
  final dynamic departureLocation;
  final dynamic arrivalLocation;

  const LegDescriptionEntities({
    this.departureDate,
    this.departureLocation,
    this.arrivalLocation,
  });

  @override
  List<Object?> get props => [
    departureDate,
    departureLocation,
    arrivalLocation,
  ];
}

class PartialPaymentEntities extends Equatable {
  final bool? partialPayment;
  final dynamic paymentPercentage;
  final dynamic travelDateFromNow;
  final dynamic note;

  const PartialPaymentEntities({
    this.partialPayment,
    this.paymentPercentage,
    this.travelDateFromNow,
    this.note,
  });

  @override
  List<Object?> get props => [
    partialPayment,
    paymentPercentage,
    travelDateFromNow,
    note,
  ];
}

class DataPassengerEntities extends Equatable {
  final dynamic type;
  final dynamic number;
  final PassengerFareEntities? fare;

  const DataPassengerEntities({this.type, this.number, this.fare});

  @override
  List<Object?> get props => [type, number, fare];
}

class PassengerFareEntities extends Equatable {
  final dynamic tax;
  final double? baseFare;
  final double? totalFare;
  final dynamic ait;
  final dynamic discount;

  const PassengerFareEntities({
    this.tax,
    this.baseFare,
    this.totalFare,
    this.ait,
    this.discount,
  });

  @override
  List<Object?> get props => [tax, baseFare, totalFare, ait, discount];
}
