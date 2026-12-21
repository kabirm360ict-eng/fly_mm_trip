import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/special_offer_details_response_entities.dart';

part 'special_offer_details_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SpecialOfferDetailsResponseModel {
  final bool? success;
  final dynamic message;
  final SpecialOfferDetailsResponseDataModel? data;

  SpecialOfferDetailsResponseModel({this.success, this.message, this.data});

  factory SpecialOfferDetailsResponseModel.fromJson(Map<String, dynamic> json) => _$SpecialOfferDetailsResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$SpecialOfferDetailsResponseModelToJson(this);

  SpecialOfferDetailsResponseEntities toEntity() => SpecialOfferDetailsResponseEntities(success: success, message: message, data: data?.toEntity());
}

@JsonSerializable()
class SpecialOfferDetailsResponseDataModel {
  final dynamic id;
  final dynamic title;
  final dynamic description;
  final dynamic photo;
  final dynamic type;
  final dynamic status;
  @JsonKey(name: 'created_by_id')
  final dynamic createdById;
  final dynamic video;
  final dynamic panel;
  @JsonKey(name: 'created_by_name')
  final dynamic createdByName;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  SpecialOfferDetailsResponseDataModel({
    this.id,
    this.title,
    this.description,
    this.photo,
    this.type,
    this.status,
    this.createdById,
    this.video,
    this.panel,
    this.createdByName,
    this.createdAt,
  });

  factory SpecialOfferDetailsResponseDataModel.fromJson(Map<String, dynamic> json) => _$SpecialOfferDetailsResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$SpecialOfferDetailsResponseDataModelToJson(this);

  SpecialOfferDetailsResponseDataEntities toEntity() => SpecialOfferDetailsResponseDataEntities(
    id: id,
    title: title,
    description: description,
    photo: photo,
    type: type,
    status: status,
    createdById: createdById,
    video: video,
    panel: panel,
    createdByName: createdByName,
    createdAt: createdAt,
  );
}
