import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/get_umrah_package_response_entities.dart';

part 'get_umrah_package_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class GetUmrahPackageResponseModel {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<GetUmrahPackageResponseDataModel>? data;

  const GetUmrahPackageResponseModel({this.success, this.message, this.total, this.data});

  factory GetUmrahPackageResponseModel.fromJson(Map<String, dynamic> json) => _$GetUmrahPackageResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$GetUmrahPackageResponseModelToJson(this);

  GetUmrahPackageResponseEntities toEntity() {
    return GetUmrahPackageResponseEntities(success: success, message: message, total: total, data: data?.map((e) => e.toEntity()).toList());
  }

  GetUmrahPackageResponseEntities toEntities() => toEntity();
}

@JsonSerializable()
class GetUmrahPackageResponseDataModel {
  final dynamic id;
  @JsonKey(name: 'package_name')
  final dynamic packageName;
  final dynamic duration;
  @JsonKey(name: 'valid_till_date')
  final DateTime? validTillDate;
  @JsonKey(name: 'group_size')
  final dynamic groupSize;
  @JsonKey(name: 'b2c_price_per_person')
  final dynamic b2CPricePerPerson;
  @JsonKey(name: 'b2c_discount')
  final dynamic b2CDiscount;
  @JsonKey(name: 'b2c_discount_type')
  final dynamic b2CDiscountType;
  final dynamic slug;
  final List<ImageModel>? images;

  const GetUmrahPackageResponseDataModel({
    this.id,
    this.packageName,
    this.duration,
    this.validTillDate,
    this.groupSize,
    this.b2CPricePerPerson,
    this.b2CDiscount,
    this.b2CDiscountType,
    this.slug,
    this.images,
  });

  factory GetUmrahPackageResponseDataModel.fromJson(Map<String, dynamic> json) => _$GetUmrahPackageResponseDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$GetUmrahPackageResponseDataModelToJson(this);

  GetUmrahPackageResponseDataEntities toEntity() {
    return GetUmrahPackageResponseDataEntities(
      id: id,
      packageName: packageName,
      duration: duration,
      validTillDate: validTillDate,
      groupSize: groupSize,
      b2CPricePerPerson: b2CPricePerPerson,
      b2CDiscount: b2CDiscount,
      b2CDiscountType: b2CDiscountType,
      slug: slug,
      images: images?.map((e) => e.toEntity()).toList(),
    );
  }

  GetUmrahPackageResponseDataEntities toEntities() => toEntity();
}

@JsonSerializable()
class ImageModel {
  final dynamic id;
  final dynamic photo;

  const ImageModel({this.id, this.photo});

  factory ImageModel.fromJson(Map<String, dynamic> json) => _$ImageModelFromJson(json);

  Map<String, dynamic> toJson() => _$ImageModelToJson(this);

  ImageEntities toEntity() {
    return ImageEntities(id: id, photo: photo);
  }

  ImageEntities toEntities() => toEntity();
}
