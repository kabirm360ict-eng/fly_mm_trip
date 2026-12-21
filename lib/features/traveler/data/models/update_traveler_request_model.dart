import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/update_traveler_request_entities.dart'; 
part 'update_traveler_request_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class UpdateTravelerRequestModel {
  final dynamic reference;
  @JsonKey(name: 'mid_name')
  final dynamic midName;
  @JsonKey(name: 'sur_name')
  final dynamic surName;
  final dynamic phone;
  final dynamic status;
  final dynamic email;
  @JsonKey(name: 'date_of_birth')
  final DateTime? dateOfBirth;
  @JsonKey(name: 'passport_expire_date')
  final DateTime? passportExpireDate;
  @JsonKey(name: 'passport_number')
  final dynamic passportNumber;
  @JsonKey(name: 'frequent_flyer_number')
  final dynamic frequentFlyerNumber;
  @JsonKey(name: 'frequent_flyer_airline')
  final dynamic frequentFlyerAirline;

  const UpdateTravelerRequestModel({
    this.reference,
    this.midName,
    this.surName,
    this.phone,
    this.status,
    this.email,
    this.dateOfBirth,
    this.passportExpireDate,
    this.passportNumber,
    this.frequentFlyerNumber,
    this.frequentFlyerAirline,
  });

  factory UpdateTravelerRequestModel.fromJson(Map<String, dynamic> json) => _$UpdateTravelerRequestModelFromJson(json);
  Map<String, dynamic> toJson() => _$UpdateTravelerRequestModelToJson(this);

  factory UpdateTravelerRequestModel.fromEntities(UpdateTravelerRequestEntities entity) {
    return UpdateTravelerRequestModel(
      reference: entity.reference,
      midName: entity.midName,
      surName: entity.surName,
      phone: entity.phone,
      status: entity.status,
      email: entity.email,
      dateOfBirth: entity.dateOfBirth,
      passportExpireDate: entity.passportExpireDate,
      passportNumber: entity.passportNumber,
      frequentFlyerNumber: entity.frequentFlyerNumber,
      frequentFlyerAirline: entity.frequentFlyerAirline,
    );
  }

  UpdateTravelerRequestEntities toEntities() {
    return UpdateTravelerRequestEntities(
      reference: reference,
      midName: midName,
      surName: surName,
      phone: phone,
      status: status,
      email: email,
      dateOfBirth: dateOfBirth,
      passportExpireDate: passportExpireDate,
      passportNumber: passportNumber,
      frequentFlyerNumber: frequentFlyerNumber,
      frequentFlyerAirline: frequentFlyerAirline,
    );
  }
}
