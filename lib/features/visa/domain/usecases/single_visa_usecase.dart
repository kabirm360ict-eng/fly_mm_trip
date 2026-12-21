import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/single_visa_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/repositories/visa_repositories.dart';
import '../../../../core/errors/failures.dart';

@injectable
class SingleVisaUsecase {
  final VisaRepositories repositories;

  SingleVisaUsecase({required this.repositories});

  Future<Either<Failure, SingleVisaListResponseEntities>> call({required String id}) async {
    return await repositories.getSingleVisa(id: id);
  }
}
