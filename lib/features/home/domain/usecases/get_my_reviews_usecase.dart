import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/get_review_response_entities.dart';
import '../repositories/home_repositories.dart';

@injectable
class GetMyReviewsUseCase {
  final HomeRepositories _homeRepositories;

  GetMyReviewsUseCase(this._homeRepositories);

  Future<Either<Failure, GetReviewResponseEntities>> call({dynamic skip, dynamic limit}) {
    return _homeRepositories.getMyReviews(skip: skip, limit: limit);
  }
}
