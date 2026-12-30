import 'package:injectable/injectable.dart';
import '../../../../../core/constant/app_urls.dart';
import '../../../../../core/network/api_client.dart';
import '../../models/hotel_booking_request_model.dart';
import '../../models/hotel_booking_response_model.dart';
import '../../models/hotel_location_model.dart';
import '../../models/hotel_rooms_request_model.dart';
import '../../models/hotel_rooms_response_model.dart';
import '../../models/hotel_recheck_request_model.dart';
import '../../models/hotel_recheck_response_model.dart';
import '../../models/hotel_search_request_model.dart';
import '../../models/hotel_search_response_model.dart';

@LazySingleton()
class HotelRemoteDataSource {
  final ApiClient _apiClient;

  HotelRemoteDataSource(this._apiClient);

  Future<HotelLocationResponseModel> getHotelLocations({dynamic skip = 0, dynamic limit = 20, dynamic search}) async {
    final queryParams = {'skip': skip, 'limit': limit};
    if (search != null && search.isNotEmpty) {
      queryParams['filter'] = search;
    }
    final response = await _apiClient.get(url: AppUrls.hotelLocation, queryParams: queryParams);
    return HotelLocationResponseModel.fromJson(response);
  }

  Future<HotelSearchResponseModel> getHotelSearch(HotelSearchRequestModel params) async {
    final response = await _apiClient.post(url: AppUrls.hotelSearch, body: params.toJson());
    return HotelSearchResponseModel.fromJson(response);
  }

  Future<HotelRoomsResponseModel> getHotelRooms(HotelRoomsRequestModel params) async {
    final response = await _apiClient.post(url: AppUrls.hotelRooms, body: params.toJson());
    return HotelRoomsResponseModel.fromJson(response);
  }

  Future<HotelRecheckResponseModel> getHotelRecheck(HotelRecheckRequestModel params) async {
    final response = await _apiClient.post(url: AppUrls.hotelRecheck, body: params.toJson());
    return HotelRecheckResponseModel.fromJson(response);
  }

  Future<HotelBookingResponseModel> createHotelBooking(HotelBookingRequestModel params) async {
    final response = await _apiClient.post(url: AppUrls.hotelBooking, body: params.toJson());
    return HotelBookingResponseModel.fromJson(response as Map<String, dynamic>);
  }
}
