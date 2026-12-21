import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/article_details_response_entities.dart';
import '../entities/articles_response_entities.dart';
import '../entities/customer_review_response_entities.dart';
import '../entities/gallery_response_entities.dart';
import '../entities/get_review_response_entities.dart';
import '../entities/offer_response_entities.dart';
import '../entities/special_offer_details_response_entities.dart';
import '../entities/special_offer_entities.dart';

abstract class HomeRepositories {
  Future<Either<Failure, GalleryResponseEntities>> galleryList();
  Future<Either<Failure, GetReviewResponseEntities>> getReviews({dynamic skip, dynamic limit});
  Future<Either<Failure, GetReviewResponseEntities>> getMyReviews({dynamic skip, dynamic limit});
  Future<Either<Failure, CustomerReviewResponseEntities>> deleteReview(dynamic id);
  Future<Either<Failure, OfferResponseEntities>> getOffers({dynamic skip, dynamic limit});
  Future<Either<Failure, SpecialOfferEntities>> getSpecialOffers({dynamic skip, dynamic limit});
  Future<Either<Failure, SpecialOfferDetailsResponseEntities>> getSpecialOfferDetails(dynamic id);
  Future<Either<Failure, ArticlesResponseEntities>> getArticles();
  Future<Either<Failure, ArticleDetailsResponseEntities>> getArticleDetails(dynamic slug);
}
