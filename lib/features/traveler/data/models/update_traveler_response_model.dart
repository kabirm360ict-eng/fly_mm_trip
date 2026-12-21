import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/update_traveler_response_entities.dart';

part 'update_traveler_response_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class UpdateTravelerResponseModel extends UpdateTravelerResponseEntities {
  const UpdateTravelerResponseModel({super.success, super.message});

  factory UpdateTravelerResponseModel.fromJson(Map<String, dynamic> json) => _$UpdateTravelerResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateTravelerResponseModelToJson(this);
}
