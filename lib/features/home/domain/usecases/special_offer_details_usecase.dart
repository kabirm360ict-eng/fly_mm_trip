import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/special_offer_details_response_entities.dart';
import '../repositories/home_repositories.dart';

@injectable
class SpecialOfferDetailsUsecase {
  final HomeRepositories _homeRepositories;

  SpecialOfferDetailsUsecase(this._homeRepositories);

  Future<Either<Failure, SpecialOfferDetailsResponseEntities>> call({dynamic id}) async {
    return await _homeRepositories.getSpecialOfferDetails(id);
  }
}
