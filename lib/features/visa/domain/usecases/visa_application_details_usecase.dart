import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/visa_application_details_response_entities.dart';
import '../repositories/visa_repositories.dart';

@injectable
class VisaApplicationDetailsUsecase {
  final VisaRepositories _repositories;

  const VisaApplicationDetailsUsecase(this._repositories);

  Future<Either<Failure, VisaApplicationDetailsResponseEntities>> call({required String id}) async {
    return await _repositories.getVisaApplicationDetails(id: id);
  }
}
