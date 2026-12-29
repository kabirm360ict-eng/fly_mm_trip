import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/list_of_tour_package_entities.dart';

part 'list_of_tour_package_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ListOfTourPackageModel {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<ListOfTourPackageDataModel>? data;

  const ListOfTourPackageModel({this.success, this.message, this.total, this.data});

  factory ListOfTourPackageModel.fromJson(Map<String, dynamic> json) => _$ListOfTourPackageModelFromJson(json);
  Map<String, dynamic> toJson() => _$ListOfTourPackageModelToJson(this);

  ListOfTourPackageEntities toEntity() {
    return ListOfTourPackageEntities(success: success, message: message, total: total, data: data?.map((e) => e.toEntity()).toList());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class ListOfTourPackageDataModel {
  final dynamic id;
  final dynamic title;
  final dynamic type;
  @JsonKey(name: "tour_type")
  final dynamic tourType;
  final dynamic duration;
  @JsonKey(name: "duration_night")
  final dynamic durationNight;
  final dynamic details;
  @JsonKey(name: "valid_till_date")
  final DateTime? validTillDate;
  @JsonKey(name: "created_at")
  final DateTime? createdAt;
  @JsonKey(name: "b2b_adult_price")
  final dynamic b2BAdultPrice;
  @JsonKey(name: "b2c_adult_price")
  final dynamic b2CAdultPrice;
  @JsonKey(name: "b2c_child_price")
  final dynamic b2CChildPrice;
  @JsonKey(name: "b2b_child_price")
  final dynamic b2BChildPrice;
  @JsonKey(name: "b2b_discount")
  final dynamic b2BDiscount;
  @JsonKey(name: "b2c_discount")
  final dynamic b2CDiscount;
  @JsonKey(name: "b2b_discount_type")
  final dynamic b2BDiscountType;
  @JsonKey(name: "b2c_discount_type")
  final dynamic b2CDiscountType;
  final bool? status;
  @JsonKey(name: "group_size")
  final dynamic groupSize;
  @JsonKey(name: "city_name")
  final dynamic cityName;
  @JsonKey(name: "country_name")
  final dynamic countryName;
  final dynamic photo;

  const ListOfTourPackageDataModel({
    this.id,
    this.title,
    this.type,
    this.tourType,
    this.duration,
    this.durationNight,
    this.details,
    this.validTillDate,
    this.createdAt,
    this.b2BAdultPrice,
    this.b2CAdultPrice,
    this.b2CChildPrice,
    this.b2BChildPrice,
    this.b2BDiscount,
    this.b2CDiscount,
    this.b2BDiscountType,
    this.b2CDiscountType,
    this.status,
    this.groupSize,
    this.cityName,
    this.countryName,
    this.photo,
  });

  factory ListOfTourPackageDataModel.fromJson(Map<String, dynamic> json) => _$ListOfTourPackageDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$ListOfTourPackageDataModelToJson(this);

  ListOfTourPackageDataEntities toEntity() {
    return ListOfTourPackageDataEntities(
      id: id,
      title: title,
      type: type,
      tourType: tourType,
      duration: duration,
      durationNight: durationNight,
      details: details,
      validTillDate: validTillDate,
      createdAt: createdAt,
      b2BAdultPrice: b2BAdultPrice,
      b2CAdultPrice: b2CAdultPrice,
      b2CChildPrice: b2CChildPrice,
      b2BChildPrice: b2BChildPrice,
      b2BDiscount: b2BDiscount,
      b2CDiscount: b2CDiscount,
      b2BDiscountType: b2BDiscountType,
      b2CDiscountType: b2CDiscountType,
      status: status,
      groupSize: groupSize,
      cityName: cityName,
      countryName: countryName,
      photo: photo,
    );
  }
}
