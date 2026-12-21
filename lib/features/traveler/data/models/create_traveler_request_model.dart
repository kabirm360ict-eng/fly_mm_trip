import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/create_traveler_request_entities.dart';

part 'create_traveler_request_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, includeIfNull: false)
class CreateTravelerRequestModel {
  final dynamic type;
  final dynamic reference;
  final dynamic midName;
  final dynamic surName;
  final DateTime? dateOfBirth;
  final dynamic email;
  final dynamic phone;
  final dynamic passportNumber;
  final DateTime? passportExpireDate;
  // final dynamic city;
  final dynamic country;
  final dynamic gender;

  const CreateTravelerRequestModel({
    this.type,
    this.reference,
    this.midName,
    this.surName,
    this.dateOfBirth,
    this.email,
    this.phone,
    this.passportNumber,
    this.passportExpireDate,
    // this.city,
    this.country,
    this.gender,
  });

  factory CreateTravelerRequestModel.fromEntities(CreateTravelerRequestEntities entities) {
    return CreateTravelerRequestModel(
      type: entities.type,
      reference: entities.reference,
      midName: entities.midName,
      surName: entities.surName,
      dateOfBirth: entities.dateOfBirth,
      email: entities.email,
      phone: entities.phone,
      passportNumber: entities.passportNumber,
      passportExpireDate: entities.passportExpireDate,
      // city: entities.city,
      country: entities.country,
      gender: entities.gender,
    );
  }

  factory CreateTravelerRequestModel.fromJson(Map<String, dynamic> json) =>
      _$CreateTravelerRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateTravelerRequestModelToJson(this);
}
