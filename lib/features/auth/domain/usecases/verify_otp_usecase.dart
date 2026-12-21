import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/verify_otp_request_entities.dart';
import '../../domain/entities/verify_otp_response_entities.dart';
import '../../domain/repositories/auth_repositories.dart';

@lazySingleton
class VerifyOtpUsecase {
  final AuthRepositories _repository;

  VerifyOtpUsecase(this._repository);

  Future<Either<Failure, VerifyOtpResponseEntities>> call(
    VerifyOtpRequestEntities request,
  ) async {
    return await _repository.verifyOtp(request);
  }
}
