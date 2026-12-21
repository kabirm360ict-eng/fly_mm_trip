import 'package:equatable/equatable.dart';

class VisaCountryResponseEntities extends Equatable {
  final bool? success;
  final dynamic total;
  final List<VisaCountryResponseDataEntities>? data;

  const VisaCountryResponseEntities({this.success, this.total, this.data});

  @override
  List<Object?> get props => [success, total, data];
}

class VisaCountryResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic name;
  final dynamic iso;

  const VisaCountryResponseDataEntities({this.id, this.name, this.iso});

  @override
  List<Object?> get props => [id, name, iso];
}