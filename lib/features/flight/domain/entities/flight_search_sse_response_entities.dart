import 'package:equatable/equatable.dart';

class FlightSearchSseResponseEntities extends Equatable {
  final dynamic searchId;
  final dynamic flightId;
  final dynamic apiSearchId;
  final bool? bookingBlock;
  final PartialPaymentEntity? partialPayment;
  final bool? directTicketIssue;
  final bool? priceChanged;
  final bool? domesticFlight;
  final dynamic journeyType;
  final dynamic api;
  final FlightSearchSseResponseEntitiesFareEntity? fare;
  final bool? refundable;
  final dynamic carrierCode;
  final dynamic carrierName;
  final dynamic carrierLogo;
  final DateTime? ticketLastDate;
  final dynamic ticketLastTime;
  final List<FlightEntity>? flights;
  final List<FlightSearchSseResponseEntitiesPassengerEntity>? passengers;
  final List<AvailabilityEntity>? availability;
  final List<LegDescriptionEntity>? legDescription;

  const FlightSearchSseResponseEntities({
    this.searchId,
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
    searchId,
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

class AvailabilityEntity extends Equatable {
  final dynamic fromAirport;
  final dynamic toAirport;
  final List<SegmentEntity>? segments;

  const AvailabilityEntity({this.fromAirport, this.toAirport, this.segments});
  @override
  List<Object?> get props => [fromAirport, toAirport, segments];
}

class SegmentEntity extends Equatable {
  final dynamic name;
  final List<SegmentPassengerEntity>? passenger;

  const SegmentEntity({this.name, this.passenger});
  @override
  List<Object?> get props => [name, passenger];
}

class SegmentPassengerEntity extends Equatable {
  final dynamic type;
  final dynamic count;
  final dynamic mealType;
  final dynamic mealCode;
  final dynamic cabinCode;
  final dynamic cabdynamicype;
  final dynamic bookingCode;
  final dynamic availableSeat;
  final bool? availableBreak;
  final bool? availableFareBreak;
  final dynamic baggageInfo;

  const SegmentPassengerEntity({
    this.type,
    this.count,
    this.mealType,
    this.mealCode,
    this.cabinCode,
    this.cabdynamicype,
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
    cabdynamicype,
    bookingCode,
    availableSeat,
    availableBreak,
    availableFareBreak,
    baggageInfo,
  ];
}

class FlightSearchSseResponseEntitiesFareEntity extends Equatable {
  final dynamic baseFare;
  final dynamic totalTax;
  final dynamic ait;
  final dynamic discount;
  final MarkupEntity? markup;
  final dynamic payable;
  final List<List<TaxFareEntity>>? taxFare;
  final VendorPriceEntity? vendorPrice;

  const FlightSearchSseResponseEntitiesFareEntity({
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

class MarkupEntity extends Equatable {
  final dynamic baseFare;
  final dynamic markup;

  const MarkupEntity({this.baseFare, this.markup});
  @override
  List<Object?> get props => [baseFare, markup];
}

class TaxFareEntity extends Equatable {
  final dynamic code;
  final dynamic amount;

  const TaxFareEntity({this.code, this.amount});
  @override
  List<Object?> get props => [code, amount];
}

class VendorPriceEntity extends Equatable {
  final dynamic baseFare;
  final dynamic tax;
  final dynamic charge;
  final dynamic discount;
  final dynamic grossFare;
  final dynamic netFare;

  const VendorPriceEntity({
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

class FlightEntity extends Equatable {
  final dynamic id;
  final dynamic stoppage;
  final dynamic elapsedTime;
  final List<dynamic>? layoverTime;
  final List<OptionEntity>? options;

  const FlightEntity({
    this.id,
    this.stoppage,
    this.elapsedTime,
    this.layoverTime,
    this.options,
  });
  @override
  List<Object?> get props => [id, stoppage, elapsedTime, layoverTime, options];
}

class OptionEntity extends Equatable {
  final dynamic id;
  final dynamic elapsedTime;
  final dynamic stopCount;
  final dynamic totalMilesFlown;
  final ArrivalEntity? departure;
  final ArrivalEntity? arrival;
  final CarrierEntity? carrier;

  const OptionEntity({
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

class ArrivalEntity extends Equatable {
  final dynamic airport;
  final dynamic city;
  final dynamic airportCode;
  final dynamic cityCode;
  final dynamic country;
  final dynamic time;
  final DateTime? date;
  final dynamic terminal;

  const ArrivalEntity({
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

class CarrierEntity extends Equatable {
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

  const CarrierEntity({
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

class PartialPaymentEntity extends Equatable {
  final bool? partialPayment;
  final dynamic paymentPercentage;
  final dynamic travelDateFromNow;
  final dynamic note;

  const PartialPaymentEntity({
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

class FlightSearchSseResponseEntitiesPassengerEntity extends Equatable {
  final dynamic type;
  final dynamic number;
  final PassengerFareEntity? fare;

  const FlightSearchSseResponseEntitiesPassengerEntity({
    this.type,
    this.number,
    this.fare,
  });
  @override
  List<Object?> get props => [type, number, fare];
}

class PassengerFareEntity extends Equatable {
  final dynamic tax;
  final dynamic baseFare;
  final dynamic totalFare;
  final dynamic ait;
  final dynamic discount;

  const PassengerFareEntity({
    this.tax,
    this.baseFare,
    this.totalFare,
    this.ait,
    this.discount,
  });
  @override
  List<Object?> get props => [tax, baseFare, totalFare, ait, discount];
}

class LegDescriptionEntity extends Equatable {
  final dynamic departureDate;
  final dynamic departureLocation;
  final dynamic arrivalLocation;

  const LegDescriptionEntity({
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
