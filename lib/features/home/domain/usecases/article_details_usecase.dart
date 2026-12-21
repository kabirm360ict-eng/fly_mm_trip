import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/article_details_response_entities.dart';
import '../repositories/home_repositories.dart';

@injectable
class ArticleDetailsUsecase {
  final HomeRepositories homeRepositories;

  ArticleDetailsUsecase(this.homeRepositories);

  Future<Either<Failure, ArticleDetailsResponseEntities>> call({dynamic slug}) async {
    return await homeRepositories.getArticleDetails(slug);
  }

  Future<Either<Failure, ArticleDetailsResponseEntities>> getArticleDetails(dynamic slug) {
    return homeRepositories.getArticleDetails(slug);
  }
}
