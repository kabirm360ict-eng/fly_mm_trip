import 'package:equatable/equatable.dart';

class GetCityResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final List<GetCityResponseDataEntities>? data;

  const GetCityResponseEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class GetCityResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic name;

  const GetCityResponseDataEntities({this.id, this.name});

  @override
  List<Object?> get props => [id, name];
}
