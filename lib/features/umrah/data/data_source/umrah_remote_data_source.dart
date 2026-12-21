import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/local_db/auth_db.dart';
import '../../../../core/network/api_client.dart';
import '../models/book_umrah_package_request_model.dart';
import '../models/book_umrah_package_response_model.dart';
import '../models/get_umrah_package_response_model.dart';
import '../models/umrah_booking_details_response_model.dart';
import '../models/umrah_booking_list_response_entities.dart';
import '../models/umrah_package_details_response_entities.dart';

@LazySingleton()
class UmrahRemoteDataSource {
  final ApiClient _apiClient;
  final AuthLocalDB _authLocalDB;

  UmrahRemoteDataSource(this._apiClient, this._authLocalDB);

  // for umrah packages
  Future<GetUmrahPackageResponseModel> searchUmrahPackages({Map<String, dynamic>? queryParams}) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: AppUrls.umrahPackageSearch, tokenAuthorization: token, queryParams: queryParams);
    return GetUmrahPackageResponseModel.fromJson(response);
  }

  // for umrah packages details
  Future<UmrahPackageDetailsResponseModel> getUmrahPackageDetails(String? slug) async {
    final token = await _authLocalDB.getToken();
    String? resolvedSlug = slug?.trim();

    // If a numeric ID was provided (e.g. from booking history/details), resolve it to the package slug
    if (resolvedSlug != null && RegExp(r'^\d+$').hasMatch(resolvedSlug)) {
      try {
        final searchResult = await searchUmrahPackages();
        final matched = searchResult.data?.firstWhere(
          (item) => item.id?.toString() == resolvedSlug,
          orElse: () => const GetUmrahPackageResponseDataModel(),
        );
        if (matched != null && matched.slug != null && matched.slug.toString().trim().isNotEmpty) {
          resolvedSlug = matched.slug.toString().trim();
        }
      } catch (e) {
        // Continue with original identifier if search resolution fails
      }
    }

    try {
      final response = await _apiClient.get(url: '${AppUrls.umrahPackageDetails}/$resolvedSlug', tokenAuthorization: token);
      return UmrahPackageDetailsResponseModel.fromJson(response);
    } on DioException catch (dioErr) {
      // Fallback: If direct request failed with 404, check package list by id or package name
      if (dioErr.response?.statusCode == 404 && resolvedSlug != null) {
        try {
          final searchResult = await searchUmrahPackages();
          final matched = searchResult.data?.firstWhere(
            (item) =>
                item.id?.toString() == slug ||
                item.slug?.toString().trim() == slug?.trim() ||
                (slug != null && item.packageName?.toString().toLowerCase().trim() == slug.toLowerCase().trim()),
            orElse: () => const GetUmrahPackageResponseDataModel(),
          );
          if (matched != null &&
              matched.slug != null &&
              matched.slug.toString().trim().isNotEmpty &&
              matched.slug.toString().trim() != resolvedSlug) {
            final fallbackResponse = await _apiClient.get(
              url: '${AppUrls.umrahPackageDetails}/${matched.slug.toString().trim()}',
              tokenAuthorization: token,
            );
            return UmrahPackageDetailsResponseModel.fromJson(fallbackResponse);
          }
        } catch (_) {}
      }
      rethrow;
    }
  }

  // for book umrah package
  Future<BookUmrahPackageResponseModel> bookUmrahPackage(BookUmrahPackageRequestModel request) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.post(url: AppUrls.umrahPackageBooking, tokenAuthorization: token, body: request.toJson());
    return BookUmrahPackageResponseModel.fromJson(response);
  }

  // for umrah booking list
  Future<UmrahBookingListResponseModel> getUmrahBookingList() async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: AppUrls.umrahBookingList, tokenAuthorization: token);
    return UmrahBookingListResponseModel.fromJson(response);
  }

  // for umrah booking details
  Future<UmrahBookingDetailsResponseModel> getUmrahBookingDetails(String? id) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: '${AppUrls.umrahPackageBooking}/$id', tokenAuthorization: token);
    return UmrahBookingDetailsResponseModel.fromJson(response);
  }
}
