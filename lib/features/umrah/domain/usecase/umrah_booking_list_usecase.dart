import 'package:injectable/injectable.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/umrah_booking_list_response_entities.dart';
import '../repositories/umrah_repositories.dart';

@injectable
class UmrahBookingListUsecase {
  final UmrahRepositories _umrahRepositories;

  UmrahBookingListUsecase(this._umrahRepositories);

  Future<Either<Failure, UmrahBookingListResponseEntities>> call() async {
    return await _umrahRepositories.getUmrahBookingList();
  }
}
