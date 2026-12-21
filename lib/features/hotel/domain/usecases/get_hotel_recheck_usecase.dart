import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/hotel_recheck_request_entities.dart';
import '../entities/hotel_recheck_response_entities.dart';
import '../repositories/hotel_repositories.dart';

@lazySingleton
class GetHotelRecheckUsecase {
  final HotelRepositories repository;

  GetHotelRecheckUsecase(this.repository);

  Future<Either<Failure, HotelRecheckResponseEntities>> call(HotelRecheckRequestEntities params) async {
    return await repository.getHotelRecheck(params);
  }
}
