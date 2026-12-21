import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/fare_rules_entities.dart';

part 'fare_rules_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true, fieldRename: FieldRename.snake)
class FareRulesModel {
  final bool? success;
  final dynamic message;
  final dynamic data;

  const FareRulesModel({this.success, this.message, this.data});

  factory FareRulesModel.fromJson(Map<String, dynamic> json) => _$FareRulesModelFromJson(json);
  Map<String, dynamic> toJson() => _$FareRulesModelToJson(this);

  FareRulesEntities toEntities() {
    return FareRulesEntities(success: success, message: message, data: data);
  }
}
