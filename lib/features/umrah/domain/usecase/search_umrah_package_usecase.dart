import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/get_umrah_package_response_entities.dart';
import '../repositories/umrah_repositories.dart';

@injectable
class SearchUmrahPackageUsecase {
  final UmrahRepositories _repository;

  SearchUmrahPackageUsecase(this._repository);

  Future<Either<Failure, GetUmrahPackageResponseEntities>> call({
    Map<String, dynamic>? queryParams,
  }) async {
    return await _repository.searchUmrahPackages(queryParams: queryParams);
  }
}
