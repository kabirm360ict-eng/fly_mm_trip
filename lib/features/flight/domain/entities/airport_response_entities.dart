import 'package:equatable/equatable.dart';

class AirportResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<AirportResponseDataEntities>? data;

  const AirportResponseEntities({
    this.success,
    this.message,
    this.total,
    this.data,
  });

  @override
  List<Object?> get props => [success, message, total, data];
}

class AirportResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic countryId;
  final dynamic country;
  final dynamic iso;
  final dynamic name;
  final dynamic iataCode;
  final dynamic cityId;
  final dynamic cityName;

  const AirportResponseDataEntities({
    this.id,
    this.countryId,
    this.country,
    this.iso,
    this.name,
    this.iataCode,
    this.cityId,
    this.cityName,
  });

  @override
  List<Object?> get props => [
    id,
    countryId,
    country,
    iso,
    name,
    iataCode,
    cityId,
    cityName,
  ];
}
