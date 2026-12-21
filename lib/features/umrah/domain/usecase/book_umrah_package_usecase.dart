import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/book_umrah_package_request_entities.dart';
import '../entities/book_umrah_package_response_entities.dart';
import '../repositories/umrah_repositories.dart';

@injectable
class BookUmrahPackageUsecase {
  final UmrahRepositories umrahRepositories;

  BookUmrahPackageUsecase(this.umrahRepositories);

  Future<Either<Failure, BookUmrahPackageResponseEntities>> call(BookUmrahPackageRequestEntities params) {
    return umrahRepositories.bookUmrahPackage(params);
  }
}
