import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/article_details_response_entities.dart';
import '../../domain/entities/articles_response_entities.dart';
import '../../domain/entities/customer_review_response_entities.dart';
import '../../domain/entities/gallery_response_entities.dart';
import '../../domain/entities/get_review_response_entities.dart';
import '../../domain/entities/offer_response_entities.dart';
import '../../domain/entities/special_offer_details_response_entities.dart';
import '../../domain/entities/special_offer_entities.dart';
import '../../domain/repositories/home_repositories.dart';
import '../data_source/home_remote_data_source.dart';

@LazySingleton(as: HomeRepositories)
class HomeRepositoriesImpl implements HomeRepositories {
  final HomeRemoteDataSource _remoteDataSource;

  HomeRepositoriesImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, GalleryResponseEntities>> galleryList() async {
    try {
      final response = await _remoteDataSource.galleryList();
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, GetReviewResponseEntities>> getReviews({dynamic skip, dynamic limit}) async {
    try {
      final response = await _remoteDataSource.getReviews(skip: skip, limit: limit);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, GetReviewResponseEntities>> getMyReviews({dynamic skip, dynamic limit}) async {
    try {
      final response = await _remoteDataSource.getMyReviews(skip: skip, limit: limit);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, CustomerReviewResponseEntities>> deleteReview(dynamic id) async {
    try {
      final response = await _remoteDataSource.deleteReview(id);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, OfferResponseEntities>> getOffers({dynamic skip, dynamic limit}) async {
    try {
      final response = await _remoteDataSource.getOffers(skip: skip, limit: limit);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, SpecialOfferEntities>> getSpecialOffers({dynamic skip, dynamic limit}) async {
    try {
      final response = await _remoteDataSource.getSpecialOffers(skip: skip, limit: limit);
      return Right(response.toEntities());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, SpecialOfferDetailsResponseEntities>> getSpecialOfferDetails(dynamic id) async {
    try {
      final response = await _remoteDataSource.getSpecialOfferDetails(id);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, ArticlesResponseEntities>> getArticles() async {
    try {
      final response = await _remoteDataSource.getArticles();
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }

  @override
  Future<Either<Failure, ArticleDetailsResponseEntities>> getArticleDetails(dynamic slug) async {
    try {
      final response = await _remoteDataSource.getArticleDetails(slug);
      return Right(response.toEntity());
    } on ServerException catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
