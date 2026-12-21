import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/change_password_request_entities.dart';
import '../entities/change_password_response_entities.dart';
import '../entities/get_profile_entitites.dart';
import '../entities/update_profile_response_entities.dart';

abstract class ProfileRepositories {
  Future<Either<Failure, GetProfileResponseEntities>> getProfile();
  Future<Either<Failure, UpdateProfileResponseEntities>> updateProfile(Map<String, dynamic> body, {Map<String, String>? files});
  Future<Either<Failure, ChangePasswordResponseEntities>> changePassword(ChangePasswordRequestEntities changePasswordRequestEntities);
}
