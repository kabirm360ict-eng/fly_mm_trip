import 'package:dartz/dartz.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/create_visa_application_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/get_visa_list_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/single_visa_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/visa_country_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/visa_type_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/get_city_response_entities.dart';
import '../../../../core/errors/failures.dart';
import '../entities/visa_application_details_response_entities.dart';
import '../entities/visa_application_list_response_entities.dart';

abstract class VisaRepositories {
  Future<Either<Failure, VisaCountryResponseEntities>> getVisaCountries({int skip = 0, int limit = 50});
  Future<Either<Failure, VisaTypeResponseEntities>> getVisaTypes();
  Future<Either<Failure, GetVisaListResponseEntities>> getVisaList({required dynamic countryId, required dynamic visaType});
  Future<Either<Failure, SingleVisaListResponseEntities>> getSingleVisa({required String id});
  Future<Either<Failure, CreateVisaApplicationResponseEntities>> createVisaApplication({
    required Map<String, dynamic> body,
    required Map<String, String> files,
  });
  Future<Either<Failure, GetCityResponseEntities>> getCityList({String? countryId});

  Future<Either<Failure, VisaApplicationListResponseEntities>> getVisaApplicationList();

  Future<Either<Failure, VisaApplicationDetailsResponseEntities>> getVisaApplicationDetails({required String id});
}
