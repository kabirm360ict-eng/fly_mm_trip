import 'package:equatable/equatable.dart';

class DreamDestinationEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final List<DreamDestinationDataEntities>? data;

  const DreamDestinationEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class DreamDestinationDataEntities extends Equatable {
  final dynamic id;
  final dynamic image;
  final dynamic title;
  final dynamic details;
  final dynamic lowestPrice;
  final dynamic originAirport;
  final dynamic destinationAirport;
  final dynamic departureDateFromNow;
  final DateTime? createdAt;
  final bool? status;

  const DreamDestinationDataEntities({
    this.id,
    this.image,
    this.title,
    this.details,
    this.lowestPrice,
    this.originAirport,
    this.destinationAirport,
    this.departureDateFromNow,
    this.createdAt,
    this.status,
  });

  @override
  List<Object?> get props => [
    id,
    image,
    title,
    details,
    lowestPrice,
    originAirport,
    destinationAirport,
    departureDateFromNow,
    createdAt,
    status,
  ];
}
