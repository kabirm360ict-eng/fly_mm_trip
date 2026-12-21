import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/offer_response_entities.dart';
import '../repositories/home_repositories.dart';

@injectable
class GetOfferUsecase {
  final HomeRepositories homeRepositories;

  GetOfferUsecase({required this.homeRepositories});

  Future<Either<Failure, OfferResponseEntities>> call({dynamic skip, dynamic limit}) async {
    return await homeRepositories.getOffers(skip: skip, limit: limit);
  }
}
