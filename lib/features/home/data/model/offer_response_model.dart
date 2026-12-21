import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/offer_response_entities.dart';
part 'offer_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class OfferResponseModel {
  final bool? success;
  final dynamic total;
  final List<OfferResponseDataModel>? data;

  const OfferResponseModel({this.success, this.total, this.data});

  factory OfferResponseModel.fromJson(Map<String, dynamic> json) => _$OfferResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$OfferResponseModelToJson(this);

  OfferResponseEntities toEntities() {
    return OfferResponseEntities(success: success, total: total, data: data?.map((e) => e.toEntities()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class OfferResponseDataModel {
  final dynamic id;
  final dynamic title;
  final dynamic description;
  final dynamic banner;
  @JsonKey(name: 'start_date')
  final DateTime? startDate;
  @JsonKey(name: 'end_date')
  final DateTime? endDate;
  final dynamic status;
  final dynamic slug;
  @JsonKey(name: 'promo_code_id')
  final dynamic promoCodeId;
  final dynamic code;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  const OfferResponseDataModel({
    this.id,
    this.title,
    this.description,
    this.banner,
    this.startDate,
    this.endDate,
    this.status,
    this.slug,
    this.promoCodeId,
    this.code,
    this.createdAt,
  });

  factory OfferResponseDataModel.fromJson(Map<String, dynamic> json) => _$OfferResponseDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$OfferResponseDataModelToJson(this);

  OfferResponseDataEntities toEntities() {
    return OfferResponseDataEntities(
      id: id,
      title: title,
      description: description,
      banner: banner,
      startDate: startDate,
      endDate: endDate,
      status: status,
      slug: slug,
      promoCodeId: promoCodeId,
      code: code,
      createdAt: createdAt,
    );
  }
}