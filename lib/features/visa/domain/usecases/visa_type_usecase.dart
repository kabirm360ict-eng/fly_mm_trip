import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/visa_type_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/repositories/visa_repositories.dart';
import '../../../../core/errors/failures.dart';

@injectable
class VisaTypeUsecase {
  final VisaRepositories repositories;

  VisaTypeUsecase({required this.repositories});

  Future<Either<Failure, VisaTypeResponseEntities>> call() async {
    return await repositories.getVisaTypes();
  }
}
