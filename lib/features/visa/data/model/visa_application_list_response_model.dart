import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/visa_application_list_response_entities.dart';

part 'visa_application_list_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class VisaApplicationListResponseModel {
  final bool? success;
  final dynamic total;
  final List<VisaApplicationListResponseDataModel>? data;

  VisaApplicationListResponseModel({this.success, this.total, this.data});

  factory VisaApplicationListResponseModel.fromJson(Map<String, dynamic> json) => _$VisaApplicationListResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisaApplicationListResponseModelToJson(this);

  VisaApplicationListResponseEntities toEntity() {
    return VisaApplicationListResponseEntities(success: success, total: total, data: data?.map((e) => e.toEntity()).toList());
  }
}

@JsonSerializable()
class VisaApplicationListResponseDataModel {
  final dynamic id;
  @JsonKey(name: 'user_id')
  final dynamic userId;
  @JsonKey(name: 'user_name')
  final dynamic username;
  @JsonKey(name: 'first_name')
  final dynamic firstName;
  @JsonKey(name: 'last_name')
  final dynamic lastName;
  @JsonKey(name: 'visa_id')
  final dynamic visaId;
  @JsonKey(name: 'max_validity')
  final dynamic maxValidity;
  final dynamic type;
  final dynamic description;
  @JsonKey(name: 'from_date')
  final dynamic fromDate;
  @JsonKey(name: 'to_date')
  final dynamic toDate;
  final dynamic traveler;
  @JsonKey(name: 'visa_fee')
  final dynamic visaFee;
  @JsonKey(name: 'processing_fee')
  final dynamic processingFee;
  final dynamic payable;
  @JsonKey(name: 'application_date')
  final DateTime? applicationDate;
  @JsonKey(name: 'contact_email')
  final dynamic contactEmail;
  @JsonKey(name: 'contact_number')
  final dynamic contactNumber;
  @JsonKey(name: 'booking_ref')
  final dynamic bookingRef;
  @JsonKey(name: 'country_name')
  final dynamic countryName;

  VisaApplicationListResponseDataModel({
    this.id,
    this.userId,
    this.username,
    this.firstName,
    this.lastName,
    this.visaId,
    this.maxValidity,
    this.type,
    this.description,
    this.fromDate,
    this.toDate,
    this.traveler,
    this.visaFee,
    this.processingFee,
    this.payable,
    this.applicationDate,
    this.contactEmail,
    this.contactNumber,
    this.bookingRef,
    this.countryName,
  });

  factory VisaApplicationListResponseDataModel.fromJson(Map<String, dynamic> json) => _$VisaApplicationListResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$VisaApplicationListResponseDataModelToJson(this);

  VisaApplicationListResponseDataEntities toEntity() {
    return VisaApplicationListResponseDataEntities(
      id: id,
      userId: userId,
      username: username,
      firstName: firstName,
      lastName: lastName,
      visaId: visaId,
      maxValidity: maxValidity,
      type: type,
      description: description,
      fromDate: fromDate,
      toDate: toDate,
      traveler: traveler,
      visaFee: visaFee,
      processingFee: processingFee,
      payable: payable,
      applicationDate: applicationDate,
      contactEmail: contactEmail,
      contactNumber: contactNumber,
      bookingRef: bookingRef,
      countryName: countryName,
    );
  }
}
