import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/flight_booking_response_entities.dart';
part 'flight_booking_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class FlightBookingResponseModel {
  final bool? success;
  final dynamic message;
  @JsonKey(name: 'invoice_id')
  final dynamic invoiceId;
  @JsonKey(name: 'invoice_number')
  final dynamic invoiceNumber;
  @JsonKey(name: 'total_amount')
  final dynamic totalAmount;
  final FlightBookingDataModel? data;

  const FlightBookingResponseModel({
    this.success,
    this.message,
    this.invoiceId,
    this.invoiceNumber,
    this.totalAmount,
    this.data,
  });

  factory FlightBookingResponseModel.fromJson(Map<String, dynamic> json) => _$FlightBookingResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$FlightBookingResponseModelToJson(this);

  FlightBookingResponseEntity toEntities() {
    return FlightBookingResponseEntity(
      success: success,
      message: message,
      invoiceId: invoiceId,
      invoiceNumber: invoiceNumber,
      totalAmount: totalAmount,
      data: data?.toEntities(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class FlightBookingDataModel {
  @JsonKey(name: 'booking_id')
  final dynamic bookingId;
  @JsonKey(name: 'booking_ref')
  final dynamic bookingRef;
  @JsonKey(name: 'gds_pnr')
  final dynamic gdsPnr;
  final dynamic status;

  const FlightBookingDataModel({
    this.bookingId,
    this.bookingRef,
    this.gdsPnr,
    this.status,
  });

  factory FlightBookingDataModel.fromJson(Map<String, dynamic> json) => _$FlightBookingDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$FlightBookingDataModelToJson(this);

  FlightBookingDataEntity toEntities() {
    return FlightBookingDataEntity(
      bookingId: bookingId,
      bookingRef: bookingRef,
      gdsPnr: gdsPnr,
      status: status,
    );
  }
}