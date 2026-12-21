import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/get_review_response_entities.dart';
import '../repositories/home_repositories.dart';

@injectable
class GetReviewUsecase {
  final HomeRepositories homeRepositories;

  GetReviewUsecase({required this.homeRepositories});

  Future<Either<Failure, GetReviewResponseEntities>> call({dynamic skip, dynamic limit}) async {
    return await homeRepositories.getReviews(skip: skip, limit: limit);
  }
}
