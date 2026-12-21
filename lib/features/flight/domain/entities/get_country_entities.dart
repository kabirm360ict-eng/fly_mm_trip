import 'package:equatable/equatable.dart';

class GetCountryEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final List<GetCountryDataEntities>? data;

  const GetCountryEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class GetCountryDataEntities extends Equatable {
  final dynamic id;
  final dynamic name;
  final dynamic iso;
  final dynamic iso3;
  final dynamic phoneCode;

  const GetCountryDataEntities({this.id, this.name, this.iso, this.iso3, this.phoneCode});

  @override
  List<Object?> get props => [id, name, iso, iso3, phoneCode];
}