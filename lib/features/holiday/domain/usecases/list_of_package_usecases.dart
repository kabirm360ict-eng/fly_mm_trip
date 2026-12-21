import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/list_of_tour_package_entities.dart';
import '../repositories/holiday_repositories.dart';

@injectable
class ListOfPackageUsecases {
  final HolidayRepositories _repository;

  ListOfPackageUsecases(this._repository);

  Future<Either<Failure, ListOfTourPackageEntities>> call({Map<String, dynamic>? queryParams}) async {
    return await _repository.getTourPackages(queryParams: queryParams);
  }
}
