import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/hotel_search_request_entities.dart';
import '../entities/hotel_search_response_entities.dart';
import '../repositories/hotel_repositories.dart';

@lazySingleton
class HotelSearchUsecase {
  final HotelRepositories _repository;

  HotelSearchUsecase(this._repository);

  Future<Either<Failure, HotelSearchResponseEntities>> call(HotelSearchRequestEntities params) async {
    return await _repository.getHotelSearch(params);
  }
}
