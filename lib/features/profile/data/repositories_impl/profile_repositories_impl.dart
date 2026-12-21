import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../models/change_password_request_model.dart';
import '../../domain/entities/change_password_request_entities.dart';
import '../../domain/entities/change_password_response_entities.dart';
import '../../domain/entities/get_profile_entitites.dart';
import '../../domain/entities/update_profile_response_entities.dart';
import '../../domain/repositories/profile_repositories.dart';
import '../data_source/profile_remote_datasource.dart';

@LazySingleton(as: ProfileRepositories)
class ProfileRepositoriesImpl implements ProfileRepositories {
  final ProfileRemoteDataSource _profileRemoteDataSource;

  ProfileRepositoriesImpl(this._profileRemoteDataSource);

  @override
  Future<Either<Failure, GetProfileResponseEntities>> getProfile() async {
    try {
      final response = await _profileRemoteDataSource.getProfile();
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, UpdateProfileResponseEntities>> updateProfile(Map<String, dynamic> body, {Map<String, String>? files}) async {
    try {
      final response = await _profileRemoteDataSource.updateProfile(body, files: files);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  // for change password
  @override
  Future<Either<Failure, ChangePasswordResponseEntities>> changePassword(
    ChangePasswordRequestEntities changePasswordRequestEntities,
  ) async {
    try {
      final response = await _profileRemoteDataSource.changePassword(ChangePasswordRequestModel.fromEntity(changePasswordRequestEntities));
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
