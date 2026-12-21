import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/forgot_password_request_entities.dart';
import '../../domain/entities/forgot_password_response_entities.dart';
import '../../domain/repositories/auth_repositories.dart';

@lazySingleton
class ForgotPasswordUsecase {
  final AuthRepositories _repository;

  ForgotPasswordUsecase(this._repository);

  Future<Either<Failure, ForgotPasswordResponseEntities>> call(
    ForgotPasswordRequestEntities request,
  ) async {
    return await _repository.forgotPassword(request);
  }
}
