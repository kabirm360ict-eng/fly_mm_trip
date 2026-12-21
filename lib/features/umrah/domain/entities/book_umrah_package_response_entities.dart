import 'package:equatable/equatable.dart';

class BookUmrahPackageResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;

  const BookUmrahPackageResponseEntities({this.success, this.message});

  @override
  List<Object?> get props => [success, message];
}
