import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/book_umrah_package_response_entities.dart';

part 'book_umrah_package_response_model.g.dart';

@JsonSerializable(includeIfNull: false, explicitToJson: true)
class BookUmrahPackageResponseModel {
  final bool? success;
  final dynamic message;

  BookUmrahPackageResponseModel({this.success, this.message});

  factory BookUmrahPackageResponseModel.fromJson(Map<String, dynamic> json) => _$BookUmrahPackageResponseModelFromJson(json);
  Map<String, dynamic> toJson() => _$BookUmrahPackageResponseModelToJson(this);

  BookUmrahPackageResponseEntities toEntities() => BookUmrahPackageResponseEntities(success: success, message: message);
}
