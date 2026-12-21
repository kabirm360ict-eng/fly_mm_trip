import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/umrah_package_details_response_entities.dart';
import '../repositories/umrah_repositories.dart';

@injectable
class UmrahPackageDetailsUsecase {
  final UmrahRepositories _umrahRepositories;

  const UmrahPackageDetailsUsecase(this._umrahRepositories);

  Future<Either<Failure, UmrahPackageDetailsResponseEntities>> call(String? slug) async {
    return await _umrahRepositories.getUmrahPackageDetails(slug);
  }
}
