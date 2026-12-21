import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/gallery_response_entities.dart';
part 'gallery_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GalleryResponseModel {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<GalleryResponseDataModel>? data;

  const GalleryResponseModel({this.success, this.message, this.total, this.data});

  factory GalleryResponseModel.fromJson(Map<String, dynamic> json) => _$GalleryResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$GalleryResponseModelToJson(this);

  GalleryResponseEntities toEntity() =>
      GalleryResponseEntities(success: success, message: message, total: total, data: data?.map((e) => e.toEntity()).toList());
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GalleryResponseDataModel {
  final dynamic id;
  final dynamic attachment;
  final dynamic title;
  final dynamic description;
  final bool? status;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  const GalleryResponseDataModel({this.id, this.attachment, this.title, this.description, this.status, this.createdAt});

  factory GalleryResponseDataModel.fromJson(Map<String, dynamic> json) => _$GalleryResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$GalleryResponseDataModelToJson(this);

  GalleryResponseDataEntities toEntity() => GalleryResponseDataEntities(
    id: id,
    attachment: attachment,
    title: title,
    description: description,
    status: status,
    createdAt: createdAt,
  );
}