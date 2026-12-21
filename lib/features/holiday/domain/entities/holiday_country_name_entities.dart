import 'package:equatable/equatable.dart';

class HolidayCountryNameEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final List<HolidayCountryNameDataEntities>? data;

  const HolidayCountryNameEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class HolidayCountryNameDataEntities extends Equatable {
  final dynamic id;
  final dynamic countryName;
  final dynamic cityCode;
  final dynamic iso;

  const HolidayCountryNameDataEntities({this.id, this.countryName, this.cityCode, this.iso});

  @override
  List<Object?> get props => [id, countryName, cityCode, iso];
}
