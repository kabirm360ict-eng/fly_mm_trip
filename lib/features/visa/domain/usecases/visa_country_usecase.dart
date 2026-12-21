import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/visa_country_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/repositories/visa_repositories.dart';
import '../../../../core/errors/failures.dart';

@injectable
class VisaCountryUsecase {
  final VisaRepositories repositories;

  VisaCountryUsecase({required this.repositories});

  Future<Either<Failure, VisaCountryResponseEntities>> call({int skip = 0, int limit = 50}) async {
    return await repositories.getVisaCountries(skip: skip, limit: limit);
  }
}
