import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/hotel_booking_request_entities.dart';
import '../../domain/entities/hotel_booking_response_entities.dart';
import '../../domain/entities/hotel_location_entities.dart';
import '../../domain/entities/hotel_search_request_entities.dart';
import '../../domain/entities/hotel_search_response_entities.dart';
import '../../domain/entities/hotel_rooms_request_entitites.dart';
import '../../domain/entities/hotel_rooms_response_entitites.dart';
import '../../domain/entities/hotel_recheck_request_entities.dart';
import '../../domain/entities/hotel_recheck_response_entities.dart';
import '../models/hotel_booking_request_model.dart';
import '../models/hotel_search_request_model.dart';
import '../models/hotel_rooms_request_model.dart';
import '../models/hotel_recheck_request_model.dart';
import '../../domain/repositories/hotel_repositories.dart';
import '../data_source/remote_data_source/hotel_remote_data_source.dart';

@LazySingleton(as: HotelRepositories)
class HotelRepositoriesImpl implements HotelRepositories {
  final HotelRemoteDataSource _remoteDataSource;

  HotelRepositoriesImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, HotelLocationResponseEntities>> getHotelLocations({int skip = 0, int limit = 20, dynamic search}) async {
    try {
      final response = await _remoteDataSource.getHotelLocations(skip: skip, limit: limit, search: search);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, HotelSearchResponseEntities>> getHotelSearch(HotelSearchRequestEntities params) async {
    try {
      final requestModel = HotelSearchRequestModel(
        currency: params.currency,
        clientNationality: params.clientNationality,
        destination: params.destination,
        code: params.code,
        name: params.name,
        rooms: params.rooms
            ?.map((r) => RoomRequestModel(adults: r.adults, noOfInfants: r.noOfInfants, childrenAges: r.childrenAges))
            .toList(),
        checkin: params.checkin,
        checkout: params.checkout,
      );
      final response = await _remoteDataSource.getHotelSearch(requestModel);
      return Right(response.toEntities()); // Since Model extends Entity, we can just return it, or response.toEntities() if we added it
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, HotelRoomsResponseEntities>> getHotelRooms(HotelRoomsRequestEntities params) async {
    try {
      final requestModel = HotelRoomsRequestModel(hcode: params.hcode, searchId: params.searchId);
      final response = await _remoteDataSource.getHotelRooms(requestModel);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, HotelRecheckResponseEntities>> getHotelRecheck(HotelRecheckRequestEntities params) async {
    try {
      final requestModel = HotelRecheckRequestModel(
        searchId: params.searchId,
        nights: params.nights,
        rooms: params.rooms?.map((r) => RoomRecheckModel(rateKey: r.rateKey, groupCode: r.groupCode)).toList(),
      );
      final response = await _remoteDataSource.getHotelRecheck(requestModel);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, HotelBookingResponseEntities>> createHotelBooking(HotelBookingRequestEntities params) async {
    try {
      final requestModel = HotelBookingRequestModel.fromEntity(params);
      final response = await _remoteDataSource.createHotelBooking(requestModel);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
