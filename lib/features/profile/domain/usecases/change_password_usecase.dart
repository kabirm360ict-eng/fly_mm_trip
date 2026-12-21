import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/change_password_request_entities.dart';
import '../entities/change_password_response_entities.dart';
import '../repositories/profile_repositories.dart';

@injectable
class ChangePasswordUseCase {
  final ProfileRepositories profileRepositories;
  ChangePasswordUseCase(this.profileRepositories);

  Future<Either<Failure, ChangePasswordResponseEntities>> call(ChangePasswordRequestEntities changePasswordRequestEntities) async {
    return await profileRepositories.changePassword(changePasswordRequestEntities);
  }
}
