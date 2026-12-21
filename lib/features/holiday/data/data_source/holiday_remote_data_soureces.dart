import 'package:injectable/injectable.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/local_db/auth_db.dart';
import '../../../../core/network/api_client.dart';
import '../model/holiday_booking_request_model.dart';
import '../model/holiday_booking_response_model.dart';
import '../model/holiday_country_name_model.dart';
import '../model/list_of_tour_package_model.dart';
import '../model/single_tour_package_model.dart';
import '../model/tour_package_booking_details_response_model.dart';
import '../model/tour_package_booking_list_response_model.dart';

@LazySingleton()
class HolidayRemoteDataSource {
  final ApiClient _apiClient;
  final AuthLocalDB _authLocalDB;

  HolidayRemoteDataSource(this._apiClient, this._authLocalDB);

  Future<ListOfTourPackageModel> getTourPackages({Map<String, dynamic>? queryParams}) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: AppUrls.tourPackage, tokenAuthorization: token, queryParams: queryParams);
    return ListOfTourPackageModel.fromJson(response);
  }

  Future<HolidayCountryNameModel> getHolidayCountryNames({Map<String, dynamic>? queryParams}) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: AppUrls.holidayCountryName, tokenAuthorization: token, queryParams: queryParams);
    return HolidayCountryNameModel.fromJson(response);
  }

  Future<SingleTourPackageModel> getSingleTourPackage({required dynamic id}) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: '${AppUrls.tourPackage}/$id', tokenAuthorization: token);
    return SingleTourPackageModel.fromJson(response);
  }

  Future<HolidayBookingResponseModel> createHolidayBooking(HolidayBookingRequestModel request) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.post(url: AppUrls.holidayBooking, tokenAuthorization: token, body: request.toJson());
    return HolidayBookingResponseModel.fromJson(response);
  }

  Future<TourPackageBookingListResponseModel> getTourPackageBookingList({Map<String, dynamic>? queryParams}) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: AppUrls.tourPackageBookingList, tokenAuthorization: token, queryParams: queryParams);
    return TourPackageBookingListResponseModel.fromJson(response);
  }

  Future<TourPackageBookingDetailsResponseModel> getTourPackageBookingDetails({required dynamic id}) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: '${AppUrls.holidayBooking}/$id', tokenAuthorization: token);
    return TourPackageBookingDetailsResponseModel.fromJson(response);
  }
}
