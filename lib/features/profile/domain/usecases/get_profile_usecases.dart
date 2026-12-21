import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/get_profile_entitites.dart';
import '../repositories/profile_repositories.dart';

@lazySingleton
class GetProfileUseCase {
  final ProfileRepositories repository;

  GetProfileUseCase(this.repository);

  Future<Either<Failure, GetProfileResponseEntities>> call() async {
    return await repository.getProfile();
  }
}
