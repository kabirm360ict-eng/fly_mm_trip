import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/sign_in_request_entities.dart';
import '../../domain/entities/sigin_in_response_entities.dart';
import '../../domain/repositories/auth_repositories.dart';

@injectable
class SignInUsecase {
  final AuthRepositories repositories;

  SignInUsecase({required this.repositories});
  Future<Either<Failure, SignInResponseEntities>> call(
    SignInRequestEntities params,
  ) {
    return repositories.signIn(params);
  }
}
