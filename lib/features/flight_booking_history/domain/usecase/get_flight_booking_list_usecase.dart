import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/get_flight_booking_list_entities.dart';
import '../repositories/get_flight_booking_list_repository.dart';

@LazySingleton()
class GetFlightBookingListUseCase {
  final GetFlightBookingListRepository repository;

  GetFlightBookingListUseCase(this.repository);

  Future<Either<Failure, GetFlightBookingListEntities>> call(GetFlightBookingListParams params) async {
    return await repository.getFlightBookingList(skip: params.skip, limit: params.limit, status: params.status);
  }
}

class GetFlightBookingListParams {
  final int skip;
  final int limit;
  final String? status;

  GetFlightBookingListParams({this.skip = 0, this.limit = 20, this.status});
}
