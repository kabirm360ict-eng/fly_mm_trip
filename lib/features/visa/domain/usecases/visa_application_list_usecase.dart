import 'package:injectable/injectable.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/visa_application_list_response_entities.dart';
import '../repositories/visa_repositories.dart';

@injectable
class GetVisaApplicationListUseCase {
  final VisaRepositories repositories;
  GetVisaApplicationListUseCase(this.repositories);

  Future<Either<Failure, VisaApplicationListResponseEntities>> call() async {
    return await repositories.getVisaApplicationList();
  }
}
