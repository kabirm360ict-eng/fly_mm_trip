import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/create_visa_application_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/repositories/visa_repositories.dart';
import '../../../../core/errors/failures.dart';

@injectable
class CreateVisaApplicationUsecase {
  final VisaRepositories repositories;

  CreateVisaApplicationUsecase({required this.repositories});

  Future<Either<Failure, CreateVisaApplicationResponseEntities>> call({
    required Map<String, dynamic> body,
    required Map<String, String> files,
  }) async {
    return await repositories.createVisaApplication(body: body, files: files);
  }
}
