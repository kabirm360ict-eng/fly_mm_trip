import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../features/auth/domain/entities/sign_in_request_entities.dart';
import '../../../../features/auth/domain/entities/sigin_in_response_entities.dart';
import '../../../../features/auth/domain/entities/sign_up_response_entities.dart';
import '../../../../features/auth/domain/entities/verify_otp_request_entities.dart';
import '../../../../features/auth/domain/entities/verify_otp_response_entities.dart';
import '../../../../features/auth/domain/entities/forgot_password_request_entities.dart';
import '../../../../features/auth/domain/entities/forgot_password_response_entities.dart';
import '../../../../features/auth/domain/entities/match_otp_request_entities.dart';
import '../../../../features/auth/domain/entities/match_otp_response_entities.dart';
import '../../../../features/auth/domain/entities/change_password_request_entities.dart';
import '../../../../features/auth/domain/entities/change_password_response_entities.dart';

abstract class AuthRepositories {
  Future<Either<Failure, SignInResponseEntities>> signIn(
    SignInRequestEntities request,
  );
  Future<Either<Failure, SignUpResponseEntities>> signUp(
    Map<String, dynamic> body, {
    Map<String, String>? files,
  });
  Future<Either<Failure, VerifyOtpResponseEntities>> verifyOtp(
    VerifyOtpRequestEntities request,
  );
  Future<Either<Failure, ForgotPasswordResponseEntities>> forgotPassword(
    ForgotPasswordRequestEntities request,
  );
  Future<Either<Failure, MatchOtpResponseEntities>> matchOtp(
    MatchOtpRequestEntities request,
  );
  Future<Either<Failure, ChangePasswordResponseEntities>> changePassword(
    ChangePasswordRequestEntities request,
  );
}