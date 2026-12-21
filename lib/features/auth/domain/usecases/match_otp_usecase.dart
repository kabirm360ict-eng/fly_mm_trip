import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/match_otp_request_entities.dart';
import '../../domain/entities/match_otp_response_entities.dart';
import '../../domain/repositories/auth_repositories.dart';

@lazySingleton
class MatchOtpUsecase {
  final AuthRepositories _repository;

  MatchOtpUsecase(this._repository);

  Future<Either<Failure, MatchOtpResponseEntities>> call(
    MatchOtpRequestEntities request,
  ) async {
    return await _repository.matchOtp(request);
  }
}
