import 'package:injectable/injectable.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/local_db/auth_db.dart';
import '../../../../core/network/api_client.dart';
import '../models/create_support_booking_response_model.dart';
import '../models/get_booking_support_details_model.dart';
import '../models/get_booking_support_list_model.dart';
import '../models/send_message_response_model.dart';

@LazySingleton()
class BookingSupportRemoteDataSource {
  final ApiClient _apiClient;
  final AuthLocalDB _authLocalDB;

  BookingSupportRemoteDataSource(this._apiClient, this._authLocalDB);

  Future<GetbookingSupportListModel> getBookingSupportList() async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: AppUrls.getBookingSupport, tokenAuthorization: token);
    return GetbookingSupportListModel.fromJson(response);
  }

  Future<GetBookingSupportDetailsModel> getBookingSupportDetails(dynamic id) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: '${AppUrls.getBookingSupport}/$id', tokenAuthorization: token);
    return GetBookingSupportDetailsModel.fromJson(response);
  }

  Future<SendMessageResponseModel> sendMessage({required dynamic id, Map<String, dynamic>? body, Map<String, String>? files}) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.multiPartPost(
      url: '${AppUrls.getBookingSupport}/$id',
      tokenAuthorization: token,
      body: body,
      files: files,
    );
    return SendMessageResponseModel.fromJson(response);
  }

  Future<CreateSupportBookingResponseModel> createSupportBooking({Map<String, dynamic>? body, Map<String, String>? files}) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.multiPartPost(url: AppUrls.getBookingSupport, tokenAuthorization: token, body: body, files: files);
    return CreateSupportBookingResponseModel.fromJson(response);
  }
}
