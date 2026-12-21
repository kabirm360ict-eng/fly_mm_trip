import 'package:equatable/equatable.dart';

class SingleDreamDestinationEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final SingleDreamDestinationDataEntities? data;

  const SingleDreamDestinationEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}

class SingleDreamDestinationDataEntities extends Equatable {
  final dynamic id;
  final dynamic image;
  final dynamic title;
  final dynamic details;
  final dynamic lowestPrice;
  final dynamic originAirport;
  final dynamic destinationAirport;
  final dynamic departureDateFromNow;
  final bool? status;
  final DateTime? createdAt;

  const SingleDreamDestinationDataEntities({
    this.id,
    this.image,
    this.title,
    this.details,
    this.lowestPrice,
    this.originAirport,
    this.destinationAirport,
    this.departureDateFromNow,
    this.status,
    this.createdAt,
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
    status,
    createdAt,
  ];
}
