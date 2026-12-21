import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/invoice_list_response_entities.dart';
part 'invoice_list_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class InvoiceListResponseModel {
  final bool? success;
  final dynamic total;
  final List<InvoiceListResponseDataModel>? data;

  InvoiceListResponseModel({this.success, this.total, this.data});
  factory InvoiceListResponseModel.fromJson(Map<String, dynamic> json) => _$InvoiceListResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$InvoiceListResponseModelToJson(this);

  InvoiceListResponseEntities toEntities() {
    return InvoiceListResponseEntities(success: success, total: total, data: data?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class InvoiceListResponseDataModel {
  final dynamic id;
  final dynamic username;
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  @JsonKey(name: 'last_name')
  final dynamic lastName;
  final dynamic email;
  @JsonKey(name: 'phone_number')
  final dynamic phoneNumber;
  @JsonKey(name: 'total_amount')
  final dynamic totalAmount;
  @JsonKey(name: 'ref_id')
  final dynamic refId;
  @JsonKey(name: 'booking_id')
  final dynamic bookingId;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  final dynamic emi;
  @JsonKey(name: 'ref_type')
  final dynamic refType;
  final dynamic due;
  @JsonKey(name: 'invoice_number')
  final dynamic invoiceNumber;
  final dynamic details;
  @JsonKey(name: 'refund_amount')
  final dynamic refundAmount;
  @JsonKey(name: 'invoice_type')
  final dynamic invoiceType;
  @JsonKey(name: 'payment_by')
  final dynamic paymentBy;
  @JsonKey(name: 'payment_gateway')
  final dynamic paymentGateway;
  @JsonKey(name: 'booking_ref')
  final dynamic bookingRef;
  @JsonKey(name: 'pnr_code')
  final dynamic pnrCode;

  InvoiceListResponseDataModel({
    this.id,
    this.username,
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
    this.totalAmount,
    this.refId,
    this.bookingId,
    this.createdAt,
    this.emi,
    this.refType,
    this.due,
    this.invoiceNumber,
    this.details,
    this.refundAmount,
    this.invoiceType,
    this.paymentBy,
    this.paymentGateway,
    this.bookingRef,
    this.pnrCode,
  });

  factory InvoiceListResponseDataModel.fromJson(Map<String, dynamic> json) => _$InvoiceListResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$InvoiceListResponseDataModelToJson(this);

  InvoiceListResponseDataEntities toEntities() {
    return InvoiceListResponseDataEntities(
      id: id,
      username: username,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      totalAmount: totalAmount,
      refId: refId,
      bookingId: bookingId,
      createdAt: createdAt,
      emi: emi,
      refType: refType,
      due: due,
      invoiceNumber: invoiceNumber,
      details: details,
      refundAmount: refundAmount,
      invoiceType: invoiceType,
      paymentBy: paymentBy,
      paymentGateway: paymentGateway,
      bookingRef: bookingRef,
      pnrCode: pnrCode,
    );
  }
}