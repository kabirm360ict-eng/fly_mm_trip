import 'package:equatable/equatable.dart';

class HotelLocationResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final List<HotelLocationResponseDataEntities>? data;

  const HotelLocationResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class HotelLocationResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic name;
  final dynamic code;
  final dynamic starCategory;
  final dynamic type;
  final dynamic cityCode;
  final dynamic cityName;
  final dynamic countryCode;
  final dynamic countryName;

  const HotelLocationResponseDataEntities({
    this.id,
    this.name,
    this.code,
    this.starCategory,
    this.type,
    this.cityCode,
    this.cityName,
    this.countryCode,
    this.countryName,
  });

  @override
  List<Object?> get props => [id, name, code, starCategory, type, cityCode, cityName, countryCode, countryName];
}
