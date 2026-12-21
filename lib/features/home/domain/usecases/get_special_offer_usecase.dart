import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/special_offer_entities.dart';
import '../repositories/home_repositories.dart';

@injectable
class GetSpecialOfferUsecase {
  final HomeRepositories homeRepositories;

  GetSpecialOfferUsecase({required this.homeRepositories});

  Future<Either<Failure, SpecialOfferEntities>> call({dynamic skip, dynamic limit}) async {
    return await homeRepositories.getSpecialOffers(skip: skip, limit: limit);
  }
}
