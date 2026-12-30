import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/hotel_booking_request_entities.dart';
import '../entities/hotel_booking_response_entities.dart';
import '../entities/hotel_location_entities.dart';
import '../entities/hotel_search_request_entities.dart';
import '../entities/hotel_search_response_entities.dart';
import '../entities/hotel_rooms_request_entitites.dart';
import '../entities/hotel_rooms_response_entitites.dart';
import '../entities/hotel_recheck_request_entities.dart';
import '../entities/hotel_recheck_response_entities.dart';

abstract class HotelRepositories {
  Future<Either<Failure, HotelLocationResponseEntities>> getHotelLocations({int skip = 0, int limit = 20, dynamic search});
  Future<Either<Failure, HotelSearchResponseEntities>> getHotelSearch(HotelSearchRequestEntities params);
  Future<Either<Failure, HotelRoomsResponseEntities>> getHotelRooms(HotelRoomsRequestEntities params);
  Future<Either<Failure, HotelRecheckResponseEntities>> getHotelRecheck(HotelRecheckRequestEntities params);
  Future<Either<Failure, HotelBookingResponseEntities>> createHotelBooking(HotelBookingRequestEntities params);
}
