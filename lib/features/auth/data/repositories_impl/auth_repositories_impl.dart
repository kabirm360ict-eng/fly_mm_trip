import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/local_db/auth_db.dart';
import '../../domain/entities/sigin_in_response_entities.dart';
import '../../domain/entities/sign_in_request_entities.dart';
import '../../domain/entities/sign_up_response_entities.dart';
import '../../domain/entities/verify_otp_request_entities.dart';
import '../../domain/entities/verify_otp_response_entities.dart';
import '../../domain/repositories/auth_repositories.dart';
import '../data_source/auth_remote_data_source.dart';
import '../models/sign_in_request_model.dart';
import '../models/verify_otp_request_model.dart';
import '../../domain/entities/forgot_password_request_entities.dart';
import '../../domain/entities/forgot_password_response_entities.dart';
import '../models/forgot_password_request_model.dart';
import '../../domain/entities/match_otp_request_entities.dart';
import '../../domain/entities/match_otp_response_entities.dart';
import '../models/match_otp_request_model.dart';
import '../../domain/entities/change_password_request_entities.dart';
import '../../domain/entities/change_password_response_entities.dart';
import '../models/change_password_request_model.dart';

@LazySingleton(as: AuthRepositories)
class AuthRepositoriesImpl implements AuthRepositories {
  final AuthRemoteDataSource _authRemoteDataSource;
  // ignore: unused_field
  final AuthLocalDB _authLocalDB;

  AuthRepositoriesImpl(this._authRemoteDataSource, this._authLocalDB);

  @override
  Future<Either<Failure, SignInResponseEntities>> signIn(
    SignInRequestEntities requestEntities,
  ) async {
    try {
      final response = await _authRemoteDataSource.signIn(
        SignInRequestModel.fromEntity(requestEntities),
      );
      final user = response.data;
      if (user == null) {
        throw ServerException(message: 'User not found.');
      }
      final accessToken = (response.accessToken ?? response.token)?.toString();
      final refreshToken = response.refreshToken?.toString();
      final expiresIn = response.expiresIn;
      if (accessToken != null && accessToken.isNotEmpty) {
        await _authLocalDB.saveSession(
          accessToken: accessToken,
          refreshToken: refreshToken,
          expiresIn: expiresIn,
        );
      }
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, SignUpResponseEntities>> signUp(
    Map<String, dynamic> body, {
    Map<String, String>? files,
  }) async {
    try {
      final response = await _authRemoteDataSource.signUp(body, files: files);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, VerifyOtpResponseEntities>> verifyOtp(
    VerifyOtpRequestEntities requestEntities,
  ) async {
    try {
      final response = await _authRemoteDataSource.verifyOtp(
        VerifyOtpRequestModel.fromEntity(requestEntities),
      );
      final token = response.token;
      if (token != null) await _authLocalDB.setToken(token);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, ForgotPasswordResponseEntities>> forgotPassword(
    ForgotPasswordRequestEntities requestEntities,
  ) async {
    try {
      final response = await _authRemoteDataSource.forgotPassword(
        ForgotPasswordRequestModel.fromEntity(requestEntities),
      );
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, MatchOtpResponseEntities>> matchOtp(
    MatchOtpRequestEntities requestEntities,
  ) async {
    try {
      final response = await _authRemoteDataSource.matchOtp(
        MatchOtpRequestModel.fromEntity(requestEntities),
      );
      // store token if exists
      final token = response.token;
      if (token != null) await _authLocalDB.setToken(token);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, ChangePasswordResponseEntities>> changePassword(
    ChangePasswordRequestEntities requestEntities,
  ) async {
    try {
      final response = await _authRemoteDataSource.changePassword(
        ChangePasswordRequestModel.fromEntity(requestEntities),
      );
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
