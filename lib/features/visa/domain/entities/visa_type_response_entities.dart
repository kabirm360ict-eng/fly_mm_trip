import 'package:equatable/equatable.dart';

class VisaTypeResponseEntities extends Equatable {
  final bool? success;
  final List<VisaTypeResponseDataEntities>? data;

  const VisaTypeResponseEntities({this.success, this.data});

  @override
  List<Object?> get props => [success, data];
}

class VisaTypeResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic name;

  const VisaTypeResponseDataEntities({this.id, this.name});

  @override
  List<Object?> get props => [id, name];
}
