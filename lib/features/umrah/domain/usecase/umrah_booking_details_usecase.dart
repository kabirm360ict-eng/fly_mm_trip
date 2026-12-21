import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/umrah_booking_details_response_entities.dart';
import '../repositories/umrah_repositories.dart';

@injectable
class UmrahBookingDetailsUsecase {
  final UmrahRepositories _umrahRepositories;

  UmrahBookingDetailsUsecase(this._umrahRepositories);

  Future<Either<Failure, UmrahBookingDetailsResponseEntities>> call(String? id) async {
    return await _umrahRepositories.getUmrahBookingDetails(id);
  }
}
