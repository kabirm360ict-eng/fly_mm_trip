import 'package:equatable/equatable.dart';

class CreateTravelerRequestEntities extends Equatable {
  final dynamic type;
  final dynamic reference;
  final dynamic midName;
  final dynamic surName;
  final DateTime? dateOfBirth;
  final dynamic email;
  final dynamic phone;
  final dynamic passportNumber;
  final DateTime? passportExpireDate;
  // final dynamic city;
  final dynamic country;
  final dynamic gender;

  const CreateTravelerRequestEntities({
    this.type,
    this.reference,
    this.midName,
    this.surName,
    this.dateOfBirth,
    this.email,
    this.phone,
    this.passportNumber,
    this.passportExpireDate,
    // this.city,
    this.country,
    this.gender,
  });

  @override
  List<Object?> get props => [
    type,
    reference,
    midName,
    surName,
    dateOfBirth,
    email,
    phone,
    passportNumber,
    passportExpireDate,
    // city,
    country,
    gender,
  ];
}
