import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/money_receipt_response_entities.dart';
part 'money_receipt_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class MoneyReceiptResponseModel {
  final bool? success;
  final dynamic total;
  final List<MoneyReceiptResponseDataModel>? data;

  const MoneyReceiptResponseModel({this.success, this.total, this.data});
  factory MoneyReceiptResponseModel.fromJson(Map<String, dynamic> json) => _$MoneyReceiptResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$MoneyReceiptResponseModelToJson(this);

  MoneyReceiptResponseEntities toEntities() {
    return MoneyReceiptResponseEntities(success: success, total: total, data: data?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class MoneyReceiptResponseDataModel {
  final dynamic id;
  @JsonKey(name: 'invoice_id')
  final dynamic invoiceId;
  final dynamic amount;
  @JsonKey(name: 'payment_time')
  final dynamic paymentTime;
  @JsonKey(name: 'transaction_id')
  final dynamic transactionId;
  @JsonKey(name: 'payment_type')
  final dynamic paymentType;
  final dynamic details;
  @JsonKey(name: 'payment_id')
  final dynamic paymentId;
  @JsonKey(name: 'payment_by')
  final dynamic paymentBy;
  @JsonKey(name: 'payment_gateway')
  final dynamic paymentGateway;
  @JsonKey(name: 'payment_slip')
  final dynamic paymentSlip;
  final dynamic username;
  final dynamic email;
  @JsonKey(name: 'phone_number')
  final dynamic phoneNumber;
  @JsonKey(name: 'invoice_number')
  final dynamic invoiceNumber;
  @JsonKey(name: 'booking_ref')
  final dynamic bookingRef;
  @JsonKey(name: 'pnr_code')
  final dynamic pnrCode;

  const MoneyReceiptResponseDataModel({
    this.id,
    this.invoiceId,
    this.amount,
    this.paymentTime,
    this.transactionId,
    this.paymentType,
    this.details,
    this.paymentId,
    this.paymentBy,
    this.paymentGateway,
    this.paymentSlip,
    this.username,
    this.email,
    this.phoneNumber,
    this.invoiceNumber,
    this.bookingRef,
    this.pnrCode,
  });

  factory MoneyReceiptResponseDataModel.fromJson(Map<String, dynamic> json) => _$MoneyReceiptResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$MoneyReceiptResponseDataModelToJson(this);
  MoneyReceiptResponseDataEntities toEntities() {
    return MoneyReceiptResponseDataEntities(
      id: id,
      invoiceId: invoiceId,
      amount: amount,
      paymentTime: paymentTime,
      transactionId: transactionId,
      paymentType: paymentType,
      details: details,
      paymentId: paymentId,
      paymentBy: paymentBy,
      paymentGateway: paymentGateway,
      paymentSlip: paymentSlip,
      username: username,
      email: email,
      phoneNumber: phoneNumber,
      invoiceNumber: invoiceNumber,
      bookingRef: bookingRef,
      pnrCode: pnrCode,
    );
  }
}
