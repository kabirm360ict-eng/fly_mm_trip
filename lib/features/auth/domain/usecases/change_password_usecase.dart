import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/change_password_request_entities.dart';
import '../../domain/entities/change_password_response_entities.dart';
import '../../domain/repositories/auth_repositories.dart';

@lazySingleton
class ChangePasswordUsecase {
  final AuthRepositories _repository;

  ChangePasswordUsecase(this._repository);

  Future<Either<Failure, ChangePasswordResponseEntities>> call(
    ChangePasswordRequestEntities request,
  ) async {
    return await _repository.changePassword(request);
  }
}
