import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/core/constant/app_urls.dart';
import '../../../../../core/network/api_client.dart';
import '../models/get_flight_booking_list_model.dart';
import '../models/get_single_flight_booking_model.dart';
import '../models/cancel_booking_model.dart';

@LazySingleton()
class FlightBookingHistoryRemoteDataSource {
  final ApiClient _apiClient;

  FlightBookingHistoryRemoteDataSource(this._apiClient);

  Future<GetFlightBookingListModel> getFlightBookingList({int skip = 0, int limit = 20, String? status}) async {
    final Map<String, String> queryParams = {'skip': skip.toString(), 'limit': limit.toString()};
    if (status != null) {
      queryParams['status'] = status;
    }
    final response = await _apiClient.get(url: AppUrls.getBookingList, queryParams: queryParams);
    return GetFlightBookingListModel.fromJson(response);
  }

  Future<GetSingleFlightBookingModel> getSingleFlightBooking(dynamic id) async {
    final response = await _apiClient.get(url: '${AppUrls.getBookingList}/$id');
    return GetSingleFlightBookingModel.fromJson(response);
  }

  Future<CancelBookingModel> cancelBooking(dynamic id) async {
    final response = await _apiClient.delete(url: '${AppUrls.cancelBooking}/$id');
    return CancelBookingModel.fromJson(response);
  }
}
