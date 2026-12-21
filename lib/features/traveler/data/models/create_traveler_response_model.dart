import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/create_traveler_response_entities.dart';

part 'create_traveler_response_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class CreateTravelerResponseModel {
  final bool? success;
  final dynamic message;

  const CreateTravelerResponseModel({this.success, this.message});

  factory CreateTravelerResponseModel.fromJson(Map<String, dynamic> json) => _$CreateTravelerResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$CreateTravelerResponseModelToJson(this);

  CreateTravelerResponseEntities toEntities() {
    return CreateTravelerResponseEntities(success: success, message: message);
  }
}
