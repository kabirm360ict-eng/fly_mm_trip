import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/hotel_rooms_request_entitites.dart';
import '../entities/hotel_rooms_response_entitites.dart';
import '../repositories/hotel_repositories.dart';

@lazySingleton
class GetHotelRoomsUsecase {
  final HotelRepositories repository;

  GetHotelRoomsUsecase(this.repository);

  Future<Either<Failure, HotelRoomsResponseEntities>> call(HotelRoomsRequestEntities params) async {
    return await repository.getHotelRooms(params);
  }
}