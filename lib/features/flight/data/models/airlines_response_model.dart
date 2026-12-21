import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/airlines_response_entities.dart';

part 'airlines_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class AirlinesResponseModel {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<AirlinesResponseDataModel>? data;

  const AirlinesResponseModel({
    this.success,
    this.message,
    this.total,
    this.data,
  });

  factory AirlinesResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AirlinesResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$AirlinesResponseModelToJson(this);

  AirlinesResponseEntities toEntities() {
    return AirlinesResponseEntities(
      success: success,
      message: message,
      total: total,
      data: data?.map((e) => e.toEntities()).toList(),
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class AirlinesResponseDataModel {
  final dynamic id;
  final dynamic code;
  final dynamic name;
  final dynamic logo;

  const AirlinesResponseDataModel({
    this.id,
    this.code,
    this.name,
    this.logo,
  });

  factory AirlinesResponseDataModel.fromJson(Map<String, dynamic> json) =>
      _$AirlinesResponseDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$AirlinesResponseDataModelToJson(this);

  AirlinesResponseDataEntities toEntities() {
    return AirlinesResponseDataEntities(
      id: id,
      code: code,
      name: name,
      logo: logo,
    );
  }
}
