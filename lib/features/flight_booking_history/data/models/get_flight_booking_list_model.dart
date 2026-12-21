import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/get_flight_booking_list_entities.dart';

part 'get_flight_booking_list_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetFlightBookingListModel {
  final bool? success;
  final dynamic message;
  final List<GetFlightBookingListDataModel>? data;
  final dynamic total;

  GetFlightBookingListModel({this.success, this.message, this.data, this.total});

  factory GetFlightBookingListModel.fromJson(Map<String, dynamic> json) => _$GetFlightBookingListModelFromJson(json);

  Map<String, dynamic> toJson() => _$GetFlightBookingListModelToJson(this);

  GetFlightBookingListEntities toEntity() =>
      GetFlightBookingListEntities(success: success, message: message, data: data?.map((e) => e.toEntity()).toList(), total: total);
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetFlightBookingListDataModel {
  @JsonKey(name: "booking_id")
  final dynamic bookingId;
  @JsonKey(name: "booking_ref")
  final dynamic bookingRef;
  @JsonKey(name: "total_passenger")
  final dynamic totalPassenger;
  // @JsonKey(name: "status")
  @JsonKey(name: "status", unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final Status? status;
  @JsonKey(name: "payable_amount")
  final dynamic payableAmount;
  @JsonKey(name: "discount")
  final dynamic discount;
  @JsonKey(name: "convenience_fee")
  final dynamic convenienceFee;
  // @JsonKey(name: "journey_type")
  @JsonKey(name: "journey_type", unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final JourneyType? journeyType;
  @JsonKey(name: "created_at")
  final DateTime? createdAt;
  @JsonKey(name: "route")
  final dynamic route;
  @JsonKey(name: "pnr_code")
  final dynamic pnrCode;
  @JsonKey(name: "due")
  final dynamic due;
  @JsonKey(name: "invoice_id")
  final dynamic invoiceId;
  @JsonKey(name: "departure_date")
  final DateTime? departureDate;

  const GetFlightBookingListDataModel({
    this.bookingId,
    this.bookingRef,
    this.totalPassenger,
    this.status,
    this.payableAmount,
    this.discount,
    this.convenienceFee,
    this.journeyType,
    this.createdAt,
    this.route,
    this.pnrCode,
    this.due,
    this.invoiceId,
    this.departureDate,
  });

  factory GetFlightBookingListDataModel.fromJson(Map<String, dynamic> json) => _$GetFlightBookingListDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$GetFlightBookingListDataModelToJson(this);

  GetFlightBookingListDataEntities toEntity() => GetFlightBookingListDataEntities(
    bookingId: bookingId,
    bookingRef: bookingRef,
    totalPassenger: totalPassenger,
    status: status,
    payableAmount: payableAmount,
    discount: discount,
    convenienceFee: convenienceFee,
    journeyType: journeyType,
    createdAt: createdAt,
    route: route,
    pnrCode: pnrCode,
    due: due,
    invoiceId: invoiceId,
    departureDate: departureDate,
  );
}
