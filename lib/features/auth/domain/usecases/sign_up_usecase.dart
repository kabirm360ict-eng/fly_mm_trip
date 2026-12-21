import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/sign_up_response_entities.dart';
import '../../domain/repositories/auth_repositories.dart';

class SignUpParams {
  final Map<String, dynamic> body;
  final Map<String, String>? files;

  SignUpParams({required this.body, this.files});
}

@lazySingleton
class SignUpUsecase {
  final AuthRepositories _repository;

  SignUpUsecase(this._repository);

  Future<Either<Failure, SignUpResponseEntities>> call(
    SignUpParams params,
  ) async {
    return await _repository.signUp(params.body, files: params.files);
  }
}
