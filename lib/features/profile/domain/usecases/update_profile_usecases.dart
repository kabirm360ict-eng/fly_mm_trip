import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/update_profile_response_entities.dart';
import '../repositories/profile_repositories.dart';

@lazySingleton
class UpdateProfileUseCase {
  final ProfileRepositories repository;

  UpdateProfileUseCase(this.repository);

  Future<Either<Failure, UpdateProfileResponseEntities>> call(Map<String, dynamic> body, {Map<String, String>? files}) async {
    return await repository.updateProfile(body, files: files);
  }
}
