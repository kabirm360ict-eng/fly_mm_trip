import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/invoice_details_response_entities.dart';
part 'invoice_details_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class InvoiceDetailsResponseModel {
  final bool? success;
  final InvoiceDetailsDataModel? data;

  const InvoiceDetailsResponseModel({this.success, this.data});

  factory InvoiceDetailsResponseModel.fromJson(Map<String, dynamic> json) => _$InvoiceDetailsResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$InvoiceDetailsResponseModelToJson(this);

  InvoiceDetailsResponseEntities toEntities() {
    return InvoiceDetailsResponseEntities(success: success, data: data?.toEntities());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class InvoiceDetailsDataModel {
  final dynamic id;
  @JsonKey(name: 'ref_id')
  final dynamic refId;
  @JsonKey(name: 'ref_type')
  final dynamic refType;
  @JsonKey(name: 'total_amount')
  final dynamic totalAmount;
  @JsonKey(name: 'due')
  final dynamic due;
  @JsonKey(name: 'emi')
  final dynamic emi;
  final dynamic details;
  @JsonKey(name: 'invoice_number')
  final dynamic invoiceNumber;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  @JsonKey(name: 'last_name')
  final dynamic lastName;
  final dynamic email;
  @JsonKey(name: 'phone_number')
  final dynamic phoneNumber;
  @JsonKey(name: 'convenience_fee')
  final dynamic convenienceFee;
  @JsonKey(name: 'flight_data')
  final FlightDataModel? flightData;
  @JsonKey(name: 'visa_data')
  final VisaDataModel? visaData;
  @JsonKey(name: 'tour_data')
  final TourDataModel? tourData;
  @JsonKey(name: 'umrah_data')
  final TourDataModel? umrahData;
  @JsonKey(name: 'money_receipt')
  final List<MoneyReceiptModel>? moneyReceipt;

  const InvoiceDetailsDataModel({
    this.id,
    this.refId,
    this.refType,
    this.totalAmount,
    this.due,
    this.emi,
    this.details,
    this.invoiceNumber,
    this.createdAt,
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
    this.convenienceFee,
    this.flightData,
    this.visaData,
    this.tourData,
    this.umrahData,
    this.moneyReceipt,
  });

  factory InvoiceDetailsDataModel.fromJson(Map<String, dynamic> json) => _$InvoiceDetailsDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$InvoiceDetailsDataModelToJson(this);

  InvoiceDetailsDataEntities toEntities() {
    return InvoiceDetailsDataEntities(
      id: id,
      refId: refId,
      refType: refType,
      totalAmount: totalAmount,
      due: due,
      emi: emi,
      details: details,
      invoiceNumber: invoiceNumber,
      createdAt: createdAt,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      convenienceFee: convenienceFee,
      flightData: flightData?.toEntities(),
      visaData: visaData?.toEntities(),
      tourData: tourData?.toEntities(),
      umrahData: umrahData?.toEntities(),
      moneyReceipt: moneyReceipt?.map((e) => e.toEntities()).toList(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class FlightDataModel {
  @JsonKey(name: 'base_fare')
  final dynamic baseFare;
  @JsonKey(name: 'total_tax')
  final dynamic totalTax;
  final dynamic ait;
  final dynamic discount;
  @JsonKey(name: 'pnr_code')
  final dynamic pnrCode;
  @JsonKey(name: 'payable_amount')
  final dynamic payableAmount;
  @JsonKey(name: 'journey_type')
  final dynamic journeyType;
  @JsonKey(name: 'total_passenger')
  final dynamic totalPassenger;
  final dynamic route;

  const FlightDataModel({
    this.baseFare,
    this.totalTax,
    this.ait,
    this.discount,
    this.pnrCode,
    this.payableAmount,
    this.journeyType,
    this.totalPassenger,
    this.route,
  });

  factory FlightDataModel.fromJson(Map<String, dynamic> json) => _$FlightDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$FlightDataModelToJson(this);

  FlightDataEntities toEntities() {
    return FlightDataEntities(
      baseFare: baseFare,
      totalTax: totalTax,
      ait: ait,
      discount: discount,
      pnrCode: pnrCode,
      payableAmount: payableAmount,
      journeyType: journeyType,
      totalPassenger: totalPassenger,
      route: route,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class VisaDataModel {
  @JsonKey(name: 'country_name')
  final dynamic countryName;
  @JsonKey(name: 'visa_fee')
  final dynamic visaFee;
  @JsonKey(name: 'processing_fee')
  final dynamic processingFee;
  final dynamic payable;
  @JsonKey(name: 'total_passenger')
  final dynamic totalPassenger;

  const VisaDataModel({
    this.countryName,
    this.visaFee,
    this.processingFee,
    this.payable,
    this.totalPassenger,
  });

  factory VisaDataModel.fromJson(Map<String, dynamic> json) => _$VisaDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisaDataModelToJson(this);

  VisaDataEntities toEntities() {
    return VisaDataEntities(
      countryName: countryName,
      visaFee: visaFee,
      processingFee: processingFee,
      payable: payable,
      totalPassenger: totalPassenger,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class MoneyReceiptModel {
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
  @JsonKey(name: 'invoice_id')
  final dynamic invoiceId;
  @JsonKey(name: 'payment_by')
  final dynamic paymentBy;
  @JsonKey(name: 'payment_gateway')
  final dynamic paymentGateway;
  @JsonKey(name: 'payment_slip')
  final dynamic paymentSlip;

  const MoneyReceiptModel({
    this.amount,
    this.paymentTime,
    this.transactionId,
    this.paymentType,
    this.details,
    this.paymentId,
    this.invoiceId,
    this.paymentBy,
    this.paymentGateway,
    this.paymentSlip,
  });

  factory MoneyReceiptModel.fromJson(Map<String, dynamic> json) => _$MoneyReceiptModelFromJson(json);
  Map<String, dynamic> toJson() => _$MoneyReceiptModelToJson(this);

  MoneyReceiptEntities toEntities() {
    return MoneyReceiptEntities(
      amount: amount,
      paymentTime: paymentTime,
      transactionId: transactionId,
      paymentType: paymentType,
      details: details,
      paymentId: paymentId,
      invoiceId: invoiceId,
      paymentBy: paymentBy,
      paymentGateway: paymentGateway,
      paymentSlip: paymentSlip,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class TourDataModel {
  @JsonKey(name: 'tour_name')
  final dynamic tourName;
  @JsonKey(name: 'country_name')
  final dynamic countryName;
  @JsonKey(name: 'traveler_adult')
  final dynamic travelerAdult;
  @JsonKey(name: 'traveler_child')
  final dynamic travelerChild;
  @JsonKey(name: 'adult_price')
  final dynamic adultPrice;
  @JsonKey(name: 'child_price')
  final dynamic childPrice;
  final dynamic discount;
  @JsonKey(name: 'discount_type')
  final dynamic discountType;

  const TourDataModel({
    this.tourName,
    this.countryName,
    this.travelerAdult,
    this.travelerChild,
    this.adultPrice,
    this.childPrice,
    this.discount,
    this.discountType,
  });

  factory TourDataModel.fromJson(Map<String, dynamic> json) => _$TourDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$TourDataModelToJson(this);

  TourDataEntities toEntities() {
    return TourDataEntities(
      tourName: tourName,
      countryName: countryName,
      travelerAdult: travelerAdult,
      travelerChild: travelerChild,
      adultPrice: adultPrice,
      childPrice: childPrice,
      discount: discount,
      discountType: discountType,
    );
  }
}
