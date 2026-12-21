import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/holiday_country_name_entities.dart';
import '../repositories/holiday_repositories.dart';

@injectable
class HolidayCountryNameUsecases {
  final HolidayRepositories _repository;

  HolidayCountryNameUsecases(this._repository);

  Future<Either<Failure, HolidayCountryNameEntities>> call({Map<String, dynamic>? queryParams}) async {
    return await _repository.getHolidayCountryNames(queryParams: queryParams);
  }
}
