import 'package:equatable/equatable.dart';

class AirlinesResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic total;
  final List<AirlinesResponseDataEntities>? data;

  const AirlinesResponseEntities({
    this.success,
    this.message,
    this.total,
    this.data,
  });

  @override
  List<Object?> get props => [success, message, total, data];
}

class AirlinesResponseDataEntities extends Equatable {
  final dynamic id;
  final dynamic code;
  final dynamic name;
  final dynamic logo;

  const AirlinesResponseDataEntities({
    this.id,
    this.code,
    this.name,
    this.logo,
  });

  @override
  List<Object?> get props => [id, code, name, logo];
}
