import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/delete_traveler_entities.dart';

part 'delete_traveler_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class DeleteTravelerModel extends DeleteTravelerEntities {
  const DeleteTravelerModel({super.success, super.message});

  factory DeleteTravelerModel.fromJson(Map<String, dynamic> json) => _$DeleteTravelerModelFromJson(json);

  Map<String, dynamic> toJson() => _$DeleteTravelerModelToJson(this);

  DeleteTravelerEntities toEntities() {
    return DeleteTravelerEntities(success: success, message: message);
  }
}
