import 'package:equatable/equatable.dart';

class UpdateTravelerRequestEntities extends Equatable {
  final dynamic reference;
  final dynamic midName;
  final dynamic surName;
  final dynamic phone;
  final dynamic status;
  final dynamic email;
  final DateTime? dateOfBirth;
  final DateTime? passportExpireDate;
  final dynamic passportNumber;
  final dynamic frequentFlyerNumber;
  final dynamic frequentFlyerAirline;

  const UpdateTravelerRequestEntities({
    this.reference,
    this.midName,
    this.surName,
    this.phone,
    this.status,
    this.email,
    this.dateOfBirth,
    this.passportExpireDate,
    this.passportNumber,
    this.frequentFlyerNumber,
    this.frequentFlyerAirline,
  });

  @override
  List<Object?> get props => [
    reference,
    midName,
    surName,
    phone,
    status,
    email,
    dateOfBirth,
    passportExpireDate,
    passportNumber,
    frequentFlyerNumber,
    frequentFlyerAirline,
  ];
}
