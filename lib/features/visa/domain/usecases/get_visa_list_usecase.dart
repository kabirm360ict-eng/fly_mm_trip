import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/features/visa/domain/entities/get_visa_list_response_entities.dart';
import 'package:fly_mm_trip/features/visa/domain/repositories/visa_repositories.dart';
import '../../../../core/errors/failures.dart';

@injectable
class GetVisaListUsecase {
  final VisaRepositories repositories;

  GetVisaListUsecase({required this.repositories});

  Future<Either<Failure, GetVisaListResponseEntities>> call({required dynamic countryId, required dynamic visaType}) async {
    return await repositories.getVisaList(countryId: countryId, visaType: visaType);
  }
}
