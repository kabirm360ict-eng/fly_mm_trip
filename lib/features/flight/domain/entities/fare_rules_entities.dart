import 'package:equatable/equatable.dart';

class FareRulesEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic data;

  const FareRulesEntities({this.success, this.message, this.data});

  @override
  List<Object?> get props => [success, message, data];
}
