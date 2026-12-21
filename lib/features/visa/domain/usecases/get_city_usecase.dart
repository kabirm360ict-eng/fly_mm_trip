import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/get_city_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/repositories/visa_repositories.dart';
import '../../../../core/errors/failures.dart';

@injectable
class GetCityUsecase {
  final VisaRepositories repositories;

  GetCityUsecase({required this.repositories});

  Future<Either<Failure, GetCityResponseEntities>> call({String? countryId}) async {
    return await repositories.getCityList(countryId: countryId);
  }
}
