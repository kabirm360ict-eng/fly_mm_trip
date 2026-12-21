import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/get_booking_support_list_entities.dart';
import '../repositories/booking_support_repositories.dart';

@lazySingleton
class GetBookingSupportListUseCase {
  final BookingSupportRepositories repository;

  GetBookingSupportListUseCase(this.repository);

  Future<Either<Failure, GetbookingSupportListEntities>> call() async {
    return await repository.getBookingSupportList();
  }
}
