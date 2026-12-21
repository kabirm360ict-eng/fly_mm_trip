import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/articles_response_entities.dart';
import '../repositories/home_repositories.dart';

@injectable
class GetArticlesUsecase {
  final HomeRepositories _repositories;

  GetArticlesUsecase(this._repositories);

  Future<Either<Failure, ArticlesResponseEntities>> call(dynamic params) async {
    return await _repositories.getArticles();
  }
}
