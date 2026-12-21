import 'package:fly_mm_trip/features/home/domain/usecases/article_details_usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/article_details_response_entities.dart';
import '../../../domain/entities/articles_response_entities.dart';
import '../../../domain/usecases/get_articles_usecase.dart';

part 'article_event.dart';
part 'article_states.dart';

@injectable
class ArticleBloc extends Bloc<ArticleEvent, ArticleState> {
  final GetArticlesUsecase getArticlesUsecase;
  final ArticleDetailsUsecase _articleDetailsUsecase;

  ArticleBloc(this.getArticlesUsecase, this._articleDetailsUsecase) : super(ArticleInitial()) {
    on<GetArticlesEvent>(_onGetArticles);
    on<GetArticleDetailsEvent>(_onGetArticleDetails);
  }

  Future<void> _onGetArticles(GetArticlesEvent event, Emitter<ArticleState> emit) async {
    emit(ArticleLoading());
    final result = await getArticlesUsecase(null);
    result.fold((failure) => emit(ArticleFailure(message: failure.message)), (response) => emit(ArticleSuccess(articlesResponseEntities: response)));
  }

  Future<void> _onGetArticleDetails(GetArticleDetailsEvent event, Emitter<ArticleState> emit) async {
    emit(ArticleDetailsLoading());
    final result = await _articleDetailsUsecase(slug: event.slug);
    result.fold(
      (failure) => emit(ArticleDetailsFailure(message: failure.message)),
      (response) => emit(ArticleDetailsSuccess(articleDetailsResponseEntities: response)),
    );
  }
}
