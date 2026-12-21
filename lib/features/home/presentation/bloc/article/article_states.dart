part of 'article_bloc.dart';

sealed class ArticleState extends Equatable {
  const ArticleState();

  @override
  List<Object?> get props => [];
}

final class ArticleInitial extends ArticleState {}

final class ArticleLoading extends ArticleState {}

final class ArticleSuccess extends ArticleState {
  final ArticlesResponseEntities articlesResponseEntities;

  const ArticleSuccess({required this.articlesResponseEntities});

  @override
  List<Object?> get props => [articlesResponseEntities];
}

final class ArticleFailure extends ArticleState {
  final String message;

  const ArticleFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

final class ArticleDetailsLoading extends ArticleState {}

final class ArticleDetailsSuccess extends ArticleState {
  final ArticleDetailsResponseEntities articleDetailsResponseEntities;

  const ArticleDetailsSuccess({required this.articleDetailsResponseEntities});

  @override
  List<Object?> get props => [articleDetailsResponseEntities];
}

final class ArticleDetailsFailure extends ArticleState {
  final String message;

  const ArticleDetailsFailure({required this.message});

  @override
  List<Object?> get props => [message];
}
