import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/customer_review_response_entities.dart';
import '../repositories/home_repositories.dart';

@injectable
class DeleteReviewUsecase {
  final HomeRepositories homeRepositories;

  DeleteReviewUsecase({required this.homeRepositories});

  Future<Either<Failure, CustomerReviewResponseEntities>> call(dynamic id) async {
    return await homeRepositories.deleteReview(id);
  }
}
