import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/hotel_location_entities.dart';
import '../repositories/hotel_repositories.dart';

@injectable
class GetHotelLocationUseCase {
  final HotelRepositories repository;

  GetHotelLocationUseCase(this.repository);

  Future<Either<Failure, HotelLocationResponseEntities>> call({int skip = 0, int limit = 20, dynamic search}) async {
    return await repository.getHotelLocations(skip: skip, limit: limit, search: search);
  }
}
