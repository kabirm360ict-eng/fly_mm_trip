import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/holiday_booking_response_entities.dart';
part 'holiday_booking_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class HolidayBookingResponseModel {
  final bool? success;
  final dynamic message;
  @JsonKey(name: 'invoice_id')
  final dynamic invoiceId;
  @JsonKey(name: 'invoice_number')
  final dynamic invoiceNumber;

  const HolidayBookingResponseModel({this.success, this.message, this.invoiceId, this.invoiceNumber});

  factory HolidayBookingResponseModel.fromJson(Map<String, dynamic> json) => _$HolidayBookingResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$HolidayBookingResponseModelToJson(this);

  HolidayBookingResponseEntities toEntity() {
    return HolidayBookingResponseEntities(success: success, message: message, invoiceId: invoiceId, invoiceNumber: invoiceNumber);
  }
}
