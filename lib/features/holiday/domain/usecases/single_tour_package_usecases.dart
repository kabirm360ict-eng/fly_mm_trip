import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/single_tour_package_entities.dart';
import '../repositories/holiday_repositories.dart';

@injectable
class SingleTourPackageUsecases {
  final HolidayRepositories _repository;

  SingleTourPackageUsecases(this._repository);

  Future<Either<Failure, SingleTourPackageEntities>> call({required dynamic id}) async {
    return await _repository.getSingleTourPackage(id: id);
  }
}
