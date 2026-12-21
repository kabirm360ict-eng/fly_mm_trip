import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/get_travelers_entities.dart';

part 'get_travelers_model.g.dart';

@JsonSerializable(
  includeIfNull: false,
  explicitToJson: true,
  fieldRename: FieldRename.snake,
)
class GetTravelersModel {
  final bool? success;
  final List<GetTravelersDataModel>? data;
  final dynamic total;
  final dynamic message;

  const GetTravelersModel({this.success, this.data, this.total, this.message});

  factory GetTravelersModel.fromJson(Map<String, dynamic> json) =>
      _$GetTravelersModelFromJson(json);

  Map<String, dynamic> toJson() => _$GetTravelersModelToJson(this);

  GetTravelersEntities toEntities() {
    return GetTravelersEntities(
      success: success,
      data: data?.map((e) => e.toEntities()).toList(),
      total: total,
      message: message,
    );
  }
}

@JsonSerializable(
  includeIfNull: false,
  explicitToJson: true,
  fieldRename: FieldRename.snake,
)
class GetTravelersDataModel {
  final dynamic id;
  final dynamic reference;
  @JsonKey(name: "mid_name")
  final dynamic midName;
  @JsonKey(name: "sur_name")
  final dynamic surName;
  final dynamic phone;
  final dynamic type;
  @JsonKey(name: "date_of_birth")
  final DateTime? dateOfBirth;
  final dynamic email;
  final dynamic city;
  @JsonKey(name: "passport_number")
  final dynamic passportNumber;
  @JsonKey(name: "passport_expire_date")
  final DateTime? passportExpireDate;
  @JsonKey(name: "frequent_flyer_number")
  final dynamic frequentFlyerNumber;
  @JsonKey(name: "frequent_flyer_airline")
  final dynamic frequentFlyerAirline;
  final dynamic country;
  @JsonKey(name: "country_id")
  final dynamic countryId;
  final dynamic gender;
  final dynamic status;
  @JsonKey(name: "visa_file")
  final dynamic visaFile;
  @JsonKey(name: "passport_file")
  final dynamic passportFile;
  final dynamic nationality;
  @JsonKey(name: "issuing_country")
  final dynamic issuingCountry;

  const GetTravelersDataModel({
    this.id,
    this.reference,
    this.midName,
    this.surName,
    this.phone,
    this.type,
    this.dateOfBirth,
    this.email,
    this.city,
    this.passportNumber,
    this.passportExpireDate,
    this.frequentFlyerNumber,
    this.frequentFlyerAirline,
    this.country,
    this.countryId,
    this.gender,
    this.status,
    this.visaFile,
    this.passportFile,
    this.nationality,
    this.issuingCountry,
  });

  factory GetTravelersDataModel.fromJson(Map<String, dynamic> json) =>
      _$GetTravelersDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$GetTravelersDataModelToJson(this);

  GetTravelersDataEntities toEntities() {
    return GetTravelersDataEntities(
      id: id,
      reference: reference,
      midName: midName,
      surName: surName,
      phone: phone,
      type: type,
      dateOfBirth: dateOfBirth,
      email: email,
      city: city,
      passportNumber: passportNumber,
      passportExpireDate: passportExpireDate,
      frequentFlyerNumber: frequentFlyerNumber,
      frequentFlyerAirline: frequentFlyerAirline,
      country: country,
      countryId: countryId,
      gender: gender,
      status: status,
      visaFile: visaFile,
      passportFile: passportFile,
      nationality: nationality,
      issuingCountry: issuingCountry,
    );
  }
}
