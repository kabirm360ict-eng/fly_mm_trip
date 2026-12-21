import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/get_booking_support_details_entities.dart';
import '../repositories/booking_support_repositories.dart';

@lazySingleton
class GetBookingSupportDetailsUseCase {
  final BookingSupportRepositories repository;

  GetBookingSupportDetailsUseCase(this.repository);

  Future<Either<Failure, GetbookingSupportDetailsEntities>> call(dynamic id) async {
    return await repository.getBookingSupportDetails(id);
  }
}
