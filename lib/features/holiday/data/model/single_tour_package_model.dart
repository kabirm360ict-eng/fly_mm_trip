import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/single_tour_package_entities.dart';
part 'single_tour_package_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SingleTourPackageModel {
  final bool? success;
  final dynamic message;
  final SingleTourPackageDataModel? data;

  const SingleTourPackageModel({this.success, this.message, this.data});
  factory SingleTourPackageModel.fromJson(Map<String, dynamic> json) => _$SingleTourPackageModelFromJson(json);
  Map<String, dynamic> toJson() => _$SingleTourPackageModelToJson(this);

  SingleTourPackageEntities toEntity() {
    return SingleTourPackageEntities(success: success, message: message, data: data?.toEntity());
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class SingleTourPackageDataModel {
  final dynamic id;
  @JsonKey(name: 'city_id')
  final dynamic cityId;
  final dynamic title;
  final dynamic details;
  @JsonKey(name: 'tour_type')
  final dynamic tourType;
  final dynamic duration;
  @JsonKey(name: 'duration_night')
  final dynamic durationNight;
  @JsonKey(name: 'is_featured')
  final bool? isFeatured;
  @JsonKey(name: 'valid_till_date')
  final DateTime? validTillDate;
  @JsonKey(name: 'group_size')
  final dynamic groupSize;
  final bool? status;
  @JsonKey(name: 'created_by')
  final dynamic createdBy;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'is_deleted')
  final bool? isDeleted;
  final dynamic itinerary;
  @JsonKey(name: 'cancellation_policy')
  final dynamic cancellationPolicy;
  final dynamic tax;
  @JsonKey(name: 'general_condition')
  final dynamic generalCondition;
  final dynamic installment;
  @JsonKey(name: 'b2b_adult_price')
  final dynamic b2BAdultPrice;
  @JsonKey(name: 'b2b_child_price')
  final dynamic b2BChildPrice;
  @JsonKey(name: 'b2c_adult_price')
  final dynamic b2CAdultPrice;
  @JsonKey(name: 'b2c_child_price')
  final dynamic b2CChildPrice;
  @JsonKey(name: 'b2b_discount')
  final dynamic b2BDiscount;
  @JsonKey(name: 'b2c_discount')
  final dynamic b2CDiscount;
  @JsonKey(name: 'b2b_discount_type')
  final dynamic b2BDiscountType;
  @JsonKey(name: 'b2c_discount_type')
  final dynamic b2CDiscountType;
  final dynamic type;
  @JsonKey(name: 'city_name')
  final dynamic cityName;
  @JsonKey(name: 'country_name')
  final dynamic countryName;
  final List<PhotoModel>? photos;
  @JsonKey(name: 'include_services')
  final List<CludeServiceModel>? includeServices;
  @JsonKey(name: 'exclude_services')
  final List<CludeServiceModel>? excludeServices;
  @JsonKey(name: 'highlight_services')
  final List<dynamic>? highlightServices;

  const SingleTourPackageDataModel({
    this.id,
    this.cityId,
    this.title,
    this.details,
    this.tourType,
    this.duration,
    this.durationNight,
    this.isFeatured,
    this.validTillDate,
    this.groupSize,
    this.status,
    this.createdBy,
    this.createdAt,
    this.isDeleted,
    this.itinerary,
    this.cancellationPolicy,
    this.tax,
    this.generalCondition,
    this.installment,
    this.b2BAdultPrice,
    this.b2BChildPrice,
    this.b2CAdultPrice,
    this.b2CChildPrice,
    this.b2BDiscount,
    this.b2CDiscount,
    this.b2BDiscountType,
    this.b2CDiscountType,
    this.type,
    this.cityName,
    this.countryName,
    this.photos,
    this.includeServices,
    this.excludeServices,
    this.highlightServices,
  });

  factory SingleTourPackageDataModel.fromJson(Map<String, dynamic> json) => _$SingleTourPackageDataModelFromJson(json);
  Map<String, dynamic> toJson() => _$SingleTourPackageDataModelToJson(this);

  SingleTourPackageDataEntities toEntity() {
    return SingleTourPackageDataEntities(
      id: id,
      cityId: cityId,
      title: title,
      details: details,
      tourType: tourType,
      duration: duration,
      durationNight: durationNight,
      isFeatured: isFeatured,
      validTillDate: validTillDate,
      groupSize: groupSize,
      status: status,
      createdBy: createdBy,
      createdAt: createdAt,
      isDeleted: isDeleted,
      itinerary: itinerary,
      cancellationPolicy: cancellationPolicy,
      tax: tax,
      generalCondition: generalCondition,
      installment: installment,
      b2BAdultPrice: b2BAdultPrice,
      b2BChildPrice: b2BChildPrice,
      b2CAdultPrice: b2CAdultPrice,
      b2CChildPrice: b2CChildPrice,
      b2BDiscount: b2BDiscount,
      b2CDiscount: b2CDiscount,
      b2BDiscountType: b2BDiscountType,
      b2CDiscountType: b2CDiscountType,
      type: type,
      cityName: cityName,
      countryName: countryName,
      photos: photos?.map((e) => e.toEntity()).toList(),
      includeServices: includeServices?.map((e) => e.toEntity()).toList(),
      excludeServices: excludeServices?.map((e) => e.toEntity()).toList(),
      highlightServices: highlightServices,
    );
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class CludeServiceModel {
  final dynamic id;
  final dynamic title;

  const CludeServiceModel({this.id, this.title});

  factory CludeServiceModel.fromJson(Map<String, dynamic> json) => _$CludeServiceModelFromJson(json);
  Map<String, dynamic> toJson() => _$CludeServiceModelToJson(this);

  CludeServiceEntities toEntity() {
    return CludeServiceEntities(id: id, title: title);
  }
}

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class PhotoModel {
  final dynamic id;
  final dynamic photo;

  const PhotoModel({this.id, this.photo});

  factory PhotoModel.fromJson(Map<String, dynamic> json) => _$PhotoModelFromJson(json);
  Map<String, dynamic> toJson() => _$PhotoModelToJson(this);

  PhotoEntities toEntity() {
    return PhotoEntities(id: id, photo: photo);
  }
}
