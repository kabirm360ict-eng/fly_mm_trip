import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/flight_revalidate_entities.dart';

part 'flight_revalidate_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class FlightRevalidateResponseModel {
  final bool? success;
  final dynamic message;
  final FlightRevalidateDataModel? data;

  const FlightRevalidateResponseModel({this.success, this.message, this.data});

  factory FlightRevalidateResponseModel.fromJson(Map<String, dynamic> json) => _$FlightRevalidateResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$FlightRevalidateResponseModelToJson(this);

  FlightRevalidateEntities toEntities() {
    return FlightRevalidateEntities(success: success, message: message, data: data?.toEntities());
  }
}

DateTime? _dateTimeFromJson(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  final str = value.toString().trim();
  if (str.isEmpty || str == 'null' || str == 'undefined') return null;
  return DateTime.tryParse(str);
}

dynamic _dateTimeToJson(DateTime? date) => date?.toIso8601String();

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class FlightRevalidateDataModel {
  @JsonKey(name: "flight_id")
  final dynamic flightId;
  @JsonKey(name: "api_search_id")
  final dynamic apiSearchId;
  @JsonKey(name: "booking_block")
  final bool? bookingBlock;
  @JsonKey(name: "partial_payment")
  final PartialPaymentModel? partialPayment;
  @JsonKey(name: "direct_ticket_issue")
  final bool? directTicketIssue;
  @JsonKey(name: "price_changed")
  final bool? priceChanged;
  @JsonKey(name: "domestic_flight")
  final bool? domesticFlight;
  @JsonKey(name: "journey_type")
  final dynamic journeyType;
  final dynamic api;
  final DataFareModel? fare;
  final bool? refundable;
  @JsonKey(name: "carrier_code")
  final dynamic carrierCode;
  @JsonKey(name: "carrier_name")
  final dynamic carrierName;
  @JsonKey(name: "carrier_logo")
  final dynamic carrierLogo;
  @JsonKey(name: "ticket_last_date", fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? ticketLastDate;
  @JsonKey(name: "ticket_last_time")
  final dynamic ticketLastTime;
  final List<FlightModel>? flights;
  final List<DataPassengerModel>? passengers;
  final List<AvailabilityModel>? availability;
  @JsonKey(name: "leg_description")
  final List<LegDescriptionModel>? legDescription;

  const FlightRevalidateDataModel({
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

  factory FlightRevalidateDataModel.fromJson(Map<String, dynamic> json) => _$FlightRevalidateDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$FlightRevalidateDataModelToJson(this);

  FlightRevalidateDataEntities toEntities() {
    return FlightRevalidateDataEntities(
      flightId: flightId,
      apiSearchId: apiSearchId,
      bookingBlock: bookingBlock,
      partialPayment: partialPayment?.toEntities(),
      directTicketIssue: directTicketIssue,
      priceChanged: priceChanged,
      domesticFlight: domesticFlight,
      journeyType: journeyType,
      api: api,
      fare: fare?.toEntities(),
      refundable: refundable,
      carrierCode: carrierCode,
      carrierName: carrierName,
      carrierLogo: carrierLogo,
      ticketLastDate: ticketLastDate,
      ticketLastTime: ticketLastTime,
      flights: flights?.map((e) => e.toEntities()).toList(),
      passengers: passengers?.map((e) => e.toEntities()).toList(),
      availability: availability?.map((e) => e.toEntities()).toList(),
      legDescription: legDescription?.map((e) => e.toEntities()).toList(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class AvailabilityModel {
  @JsonKey(name: "from_airport")
  final dynamic fromAirport;
  @JsonKey(name: "to_airport")
  final dynamic toAirport;
  final List<SegmentModel>? segments;

  const AvailabilityModel({this.fromAirport, this.toAirport, this.segments});

  factory AvailabilityModel.fromJson(Map<String, dynamic> json) => _$AvailabilityModelFromJson(json);
  Map<String, dynamic> toJson() => _$AvailabilityModelToJson(this);

  AvailabilityEntities toEntities() {
    return AvailabilityEntities(fromAirport: fromAirport, toAirport: toAirport, segments: segments?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class SegmentModel {
  final dynamic name;
  final List<SegmentPassengerModel>? passenger;

  const SegmentModel({this.name, this.passenger});

  factory SegmentModel.fromJson(Map<String, dynamic> json) => _$SegmentModelFromJson(json);
  Map<String, dynamic> toJson() => _$SegmentModelToJson(this);

  SegmentEntities toEntities() {
    return SegmentEntities(name: name, passenger: passenger?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class SegmentPassengerModel {
  final dynamic type;
  final dynamic count;
  @JsonKey(name: "meal_type")
  final dynamic mealType;
  @JsonKey(name: "meal_code")
  final dynamic mealCode;
  @JsonKey(name: "cabin_code")
  final dynamic cabinCode;
  @JsonKey(name: "cabin_type")
  final dynamic cabinType;
  @JsonKey(name: "booking_code")
  final dynamic bookingCode;
  @JsonKey(name: "available_seat")
  final dynamic availableSeat;
  @JsonKey(name: "available_break")
  final bool? availableBreak;
  @JsonKey(name: "available_fare_break")
  final bool? availableFareBreak;
  @JsonKey(name: "baggage_info")
  final dynamic baggageInfo;

  const SegmentPassengerModel({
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

  factory SegmentPassengerModel.fromJson(Map<String, dynamic> json) => _$SegmentPassengerModelFromJson(json);
  Map<String, dynamic> toJson() => _$SegmentPassengerModelToJson(this);

  SegmentPassengerEntities toEntities() {
    return SegmentPassengerEntities(
      type: type,
      count: count,
      mealType: mealType,
      mealCode: mealCode,
      cabinCode: cabinCode,
      cabinType: cabinType,
      bookingCode: bookingCode,
      availableSeat: availableSeat,
      availableBreak: availableBreak,
      availableFareBreak: availableFareBreak,
      baggageInfo: baggageInfo,
    );
  }
}

List<List<TaxFareModel>>? _taxFareFromJson(dynamic value) {
  if (value == null || value is! List) return null;
  final List<List<TaxFareModel>> result = [];
  for (final outer in value) {
    if (outer == null) continue;
    if (outer is List) {
      final List<TaxFareModel> innerList = [];
      for (final item in outer) {
        if (item is Map<String, dynamic>) {
          try {
            innerList.add(TaxFareModel.fromJson(item));
          } catch (_) {}
        }
      }
      result.add(innerList);
    } else if (outer is Map<String, dynamic>) {
      try {
        result.add([TaxFareModel.fromJson(outer)]);
      } catch (_) {}
    }
  }
  return result;
}

dynamic _taxFareToJson(List<List<TaxFareModel>>? value) => value?.map((e) => e.map((x) => x.toJson()).toList()).toList();

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class DataFareModel {
  final double? baseFare;
  final dynamic totalTax;
  final dynamic ait;
  final dynamic discount;
  final MarkupModel? markup;
  final double? payable;
  @JsonKey(name: 'tax_fare', fromJson: _taxFareFromJson, toJson: _taxFareToJson)
  final List<List<TaxFareModel>>? taxFare;
  final VendorPriceModel? vendorPrice;

  const DataFareModel({this.baseFare, this.totalTax, this.ait, this.discount, this.markup, this.payable, this.taxFare, this.vendorPrice});

  factory DataFareModel.fromJson(Map<String, dynamic> json) => _$DataFareModelFromJson(json);
  Map<String, dynamic> toJson() => _$DataFareModelToJson(this);

  DataFareEntities toEntities() {
    return DataFareEntities(
      baseFare: baseFare,
      totalTax: totalTax,
      ait: ait,
      discount: discount,
      markup: markup?.toEntities(),
      payable: payable,
      taxFare: taxFare?.map((list) => list.map((e) => e.toEntities()).toList()).toList(),
      vendorPrice: vendorPrice?.toEntities(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class MarkupModel {
  final dynamic baseFare;
  final double? markup;

  const MarkupModel({this.baseFare, this.markup});

  factory MarkupModel.fromJson(Map<String, dynamic> json) => _$MarkupModelFromJson(json);
  Map<String, dynamic> toJson() => _$MarkupModelToJson(this);

  MarkupEntities toEntities() {
    return MarkupEntities(baseFare: baseFare, markup: markup);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class TaxFareModel {
  final dynamic code;
  final dynamic amount;

  const TaxFareModel({this.code, this.amount});

  factory TaxFareModel.fromJson(Map<String, dynamic> json) => _$TaxFareModelFromJson(json);
  Map<String, dynamic> toJson() => _$TaxFareModelToJson(this);

  TaxFareEntities toEntities() {
    return TaxFareEntities(code: code, amount: amount);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class VendorPriceModel {
  final dynamic baseFare;
  final dynamic tax;
  final dynamic charge;
  final dynamic discount;
  final dynamic grossFare;
  final dynamic netFare;

  const VendorPriceModel({this.baseFare, this.tax, this.charge, this.discount, this.grossFare, this.netFare});

  factory VendorPriceModel.fromJson(Map<String, dynamic> json) => _$VendorPriceModelFromJson(json);
  Map<String, dynamic> toJson() => _$VendorPriceModelToJson(this);

  VendorPriceEntities toEntities() {
    return VendorPriceEntities(baseFare: baseFare, tax: tax, charge: charge, discount: discount, grossFare: grossFare, netFare: netFare);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class FlightModel {
  final dynamic id;
  final dynamic stoppage;
  final dynamic elapsedTime;
  final List<dynamic>? layoverTime;
  final List<OptionModel>? options;

  const FlightModel({this.id, this.stoppage, this.elapsedTime, this.layoverTime, this.options});

  factory FlightModel.fromJson(Map<String, dynamic> json) => _$FlightModelFromJson(json);
  Map<String, dynamic> toJson() => _$FlightModelToJson(this);

  FlightEntities toEntities() {
    return FlightEntities(
      id: id,
      stoppage: stoppage,
      elapsedTime: elapsedTime,
      layoverTime: layoverTime,
      options: options?.map((e) => e.toEntities()).toList(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class OptionModel {
  final dynamic id;
  final dynamic elapsedTime;
  final dynamic stopCount;
  final dynamic totalMilesFlown;
  final ArrivalModel? departure;
  final ArrivalModel? arrival;
  final CarrierModel? carrier;

  const OptionModel({this.id, this.elapsedTime, this.stopCount, this.totalMilesFlown, this.departure, this.arrival, this.carrier});

  factory OptionModel.fromJson(Map<String, dynamic> json) => _$OptionModelFromJson(json);
  Map<String, dynamic> toJson() => _$OptionModelToJson(this);

  OptionEntities toEntities() {
    return OptionEntities(
      id: id,
      elapsedTime: elapsedTime,
      stopCount: stopCount,
      totalMilesFlown: totalMilesFlown,
      departure: departure?.toEntities(),
      arrival: arrival?.toEntities(),
      carrier: carrier?.toEntities(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class ArrivalModel {
  final dynamic airport;
  final dynamic city;
  final dynamic airportCode;
  final dynamic cityCode;
  final dynamic country;
  final dynamic time;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime? date;
  final dynamic terminal;

  const ArrivalModel({this.airport, this.city, this.airportCode, this.cityCode, this.country, this.time, this.date, this.terminal});

  factory ArrivalModel.fromJson(Map<String, dynamic> json) => _$ArrivalModelFromJson(json);
  Map<String, dynamic> toJson() => _$ArrivalModelToJson(this);

  ArrivalEntities toEntities() {
    return ArrivalEntities(
      airport: airport,
      city: city,
      airportCode: airportCode,
      cityCode: cityCode,
      country: country,
      time: time,
      date: date,
      terminal: terminal,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class CarrierModel {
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

  const CarrierModel({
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

  factory CarrierModel.fromJson(Map<String, dynamic> json) => _$CarrierModelFromJson(json);
  Map<String, dynamic> toJson() => _$CarrierModelToJson(this);

  CarrierEntities toEntities() {
    return CarrierEntities(
      carrierMarketingCode: carrierMarketingCode,
      carrierMarketingAirline: carrierMarketingAirline,
      carrierMarketingLogo: carrierMarketingLogo,
      carrierMarketingFlightNumber: carrierMarketingFlightNumber,
      carrierOperatingCode: carrierOperatingCode,
      carrierOperatingAirline: carrierOperatingAirline,
      carrierOperatingLogo: carrierOperatingLogo,
      carrierOperatingFlightNumber: carrierOperatingFlightNumber,
      carrierAircraftCode: carrierAircraftCode,
      carrierAircraftName: carrierAircraftName,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class LegDescriptionModel {
  final dynamic departureDate;
  final dynamic departureLocation;
  final dynamic arrivalLocation;

  const LegDescriptionModel({this.departureDate, this.departureLocation, this.arrivalLocation});

  factory LegDescriptionModel.fromJson(Map<String, dynamic> json) => _$LegDescriptionModelFromJson(json);
  Map<String, dynamic> toJson() => _$LegDescriptionModelToJson(this);

  LegDescriptionEntities toEntities() {
    return LegDescriptionEntities(departureDate: departureDate, departureLocation: departureLocation, arrivalLocation: arrivalLocation);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class PartialPaymentModel {
  final bool? partialPayment;
  final dynamic paymentPercentage;
  final dynamic travelDateFromNow;
  final dynamic note;

  const PartialPaymentModel({this.partialPayment, this.paymentPercentage, this.travelDateFromNow, this.note});

  factory PartialPaymentModel.fromJson(Map<String, dynamic> json) => _$PartialPaymentModelFromJson(json);
  Map<String, dynamic> toJson() => _$PartialPaymentModelToJson(this);

  PartialPaymentEntities toEntities() {
    return PartialPaymentEntities(
      partialPayment: partialPayment,
      paymentPercentage: paymentPercentage,
      travelDateFromNow: travelDateFromNow,
      note: note,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class DataPassengerModel {
  final dynamic type;
  final dynamic number;
  final PassengerFareModel? fare;

  const DataPassengerModel({this.type, this.number, this.fare});

  factory DataPassengerModel.fromJson(Map<String, dynamic> json) => _$DataPassengerModelFromJson(json);
  Map<String, dynamic> toJson() => _$DataPassengerModelToJson(this);

  DataPassengerEntities toEntities() {
    return DataPassengerEntities(type: type, number: number, fare: fare?.toEntities());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class PassengerFareModel {
  final dynamic tax;
  final double? baseFare;
  final double? totalFare;
  final dynamic ait;
  final dynamic discount;

  const PassengerFareModel({this.tax, this.baseFare, this.totalFare, this.ait, this.discount});

  factory PassengerFareModel.fromJson(Map<String, dynamic> json) => _$PassengerFareModelFromJson(json);
  Map<String, dynamic> toJson() => _$PassengerFareModelToJson(this);

  PassengerFareEntities toEntities() {
    return PassengerFareEntities(tax: tax, baseFare: baseFare, totalFare: totalFare, ait: ait, discount: discount);
  }
}
