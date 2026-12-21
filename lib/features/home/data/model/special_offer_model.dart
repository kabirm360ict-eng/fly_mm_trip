import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/special_offer_entities.dart';
part 'special_offer_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SpecialOfferModel {
  final bool? success;
  final dynamic message;
  final List<SpecialOfferDataModel>? data;
  final dynamic total;

  const SpecialOfferModel({this.success, this.message, this.data, this.total});

  factory SpecialOfferModel.fromJson(Map<String, dynamic> json) => _$SpecialOfferModelFromJson(json);
  Map<String, dynamic> toJson() => _$SpecialOfferModelToJson(this);

  SpecialOfferEntities toEntities() {
    return SpecialOfferEntities(success: success, total: total, data: data?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SpecialOfferDataModel {
  final dynamic id;
  final dynamic title;
  final dynamic description;
  final dynamic photo;
  final dynamic type;
  final dynamic status;
  final dynamic video;
  @JsonKey(name: 'created_by_id')
  final dynamic createdById;
  @JsonKey(name: 'created_by_name')
  final dynamic createdByName;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  final dynamic panel;

  const SpecialOfferDataModel({
    this.id,
    this.title,
    this.description,
    this.photo,
    this.type,
    this.status,
    this.video,
    this.createdById,
    this.createdByName,
    this.createdAt,
    this.panel,
  });

  factory SpecialOfferDataModel.fromJson(Map<String, dynamic> json) => _$SpecialOfferDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$SpecialOfferDataModelToJson(this);

  SpecialOfferDataEntities toEntities() {
    return SpecialOfferDataEntities(
      id: id,
      title: title,
      description: description,
      photo: photo,
      type: type,
      status: status,
      video: video,
      createdById: createdById,
      createdByName: createdByName,
      createdAt: createdAt,
      panel: panel,
    );
  }
}
