import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/core/constant/app_urls.dart';
import 'package:fly_mm_trip/core/network/api_client.dart';
import '../../../../core/local_db/auth_db.dart';
import '../model/article_details_response_model.dart';
import '../model/articles_response_model.dart';
import '../model/customer_review_response_model.dart';
import '../model/gallery_response_model.dart';
import '../model/get_review_response_model.dart';
import '../model/offer_response_model.dart';
import '../model/special_offer_details_response_model.dart';
import '../model/special_offer_model.dart';

@LazySingleton()
class HomeRemoteDataSource {
  final ApiClient _apiClient;
  final AuthLocalDB _authLocalDB;

  HomeRemoteDataSource(this._apiClient, this._authLocalDB);

  //get gallery
  Future<GalleryResponseModel> galleryList() async {
    final response = await _apiClient.get(url: AppUrls.galleryList);
    return GalleryResponseModel.fromJson(response);
  }

  //get reviews
  Future<GetReviewResponseModel> getReviews({dynamic skip, dynamic limit}) async {
    final token = await _authLocalDB.getToken();
    final Map<String, dynamic> queryParams = {};
    if (skip != null) queryParams['skip'] = skip.toString();
    if (limit != null) queryParams['limit'] = limit.toString();

    final response = await _apiClient.get(url: AppUrls.review, queryParams: queryParams.isNotEmpty ? queryParams : null, tokenAuthorization: token);
    return GetReviewResponseModel.fromJson(response);
  }

  //get my reviews
  Future<GetReviewResponseModel> getMyReviews({dynamic skip, dynamic limit}) async {
    final token = await _authLocalDB.getToken();
    final Map<String, dynamic> queryParams = {};
    if (skip != null) queryParams['skip'] = skip.toString();
    if (limit != null) queryParams['limit'] = limit.toString();

    final response = await _apiClient.get(url: AppUrls.review, queryParams: queryParams.isNotEmpty ? queryParams : null, tokenAuthorization: token);
    return GetReviewResponseModel.fromJson(response);
  }

  //delete review
  Future<CustomerReviewResponseModel> deleteReview(dynamic id) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.delete(url: '${AppUrls.review}/$id', tokenAuthorization: token);
    return CustomerReviewResponseModel.fromJson(response);
  }

  //get offers
  Future<OfferResponseModel> getOffers({dynamic skip, dynamic limit}) async {
    final token = await _authLocalDB.getToken();
    final Map<String, dynamic> queryParams = {};
    if (skip != null) queryParams['skip'] = skip.toString();
    if (limit != null) queryParams['limit'] = limit.toString();

    final response = await _apiClient.get(url: AppUrls.offer, queryParams: queryParams.isNotEmpty ? queryParams : null, tokenAuthorization: token);
    return OfferResponseModel.fromJson(response);
  }

  //get special offers
  Future<SpecialOfferModel> getSpecialOffers({dynamic skip, dynamic limit}) async {
    // final token = await _authLocalDB.getToken();
    final Map<String, dynamic> queryParams = {};
    if (skip != null) queryParams['skip'] = skip.toString();
    if (limit != null) queryParams['limit'] = limit.toString();

    final response = await _apiClient.get(
      url: AppUrls.specialOffer,
      queryParams: queryParams.isNotEmpty ? queryParams : null,
      // tokenAuthorization: token,
    );
    return SpecialOfferModel.fromJson(response);
  }

  // for special offer details
  Future<SpecialOfferDetailsResponseModel> getSpecialOfferDetails(dynamic id) async {
    final response = await _apiClient.get(url: '${AppUrls.specialOffer}/$id');
    return SpecialOfferDetailsResponseModel.fromJson(response);
  }

  // for get articles
  Future<ArticleResponseModel> getArticles() async {
    final response = await _apiClient.get(url: AppUrls.article);
    return ArticleResponseModel.fromJson(response);
  }

  // for article details
  Future<ArticleDetailsResponseModel> getArticleDetails(dynamic slug) async {
    final encodedSlug = Uri.encodeComponent(slug.toString());
    final response = await _apiClient.get(url: '${AppUrls.article}/$encodedSlug');
    return ArticleDetailsResponseModel.fromJson(response);
  }
}
