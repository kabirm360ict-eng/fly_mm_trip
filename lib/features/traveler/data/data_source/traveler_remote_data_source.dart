import 'package:injectable/injectable.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/network/api_client.dart';
import '../models/create_traveler_response_model.dart';
import '../models/delete_traveler_model.dart';
import '../models/get_travelers_model.dart';
import '../models/update_traveler_request_model.dart';
import '../models/update_traveler_response_model.dart';

@LazySingleton()
class TravelerRemoteDataSource {
  final ApiClient _apiClient;

  TravelerRemoteDataSource(this._apiClient);

  Future<CreateTravelerResponseModel> createTraveler(Map<String, dynamic> data) async {
    final response = await _apiClient.post(url: AppUrls.travelers, body: data);
    return CreateTravelerResponseModel.fromJson(response);
  }

  Future<GetTravelersModel> getTravelers({int skip = 0, int limit = 20}) async {
    final response = await _apiClient.get(url: AppUrls.travelers, queryParams: {'skip': skip.toString(), 'limit': limit.toString()});
    return GetTravelersModel.fromJson(response);
  }

  Future<DeleteTravelerModel> deleteTraveler(int id) async {
    final response = await _apiClient.delete(url: '${AppUrls.travelers}/$id');
    return DeleteTravelerModel.fromJson(response);
  }

  Future<UpdateTravelerResponseModel> updateTraveler(int id, UpdateTravelerRequestModel request) async {
    final response = await _apiClient.patch(url: '${AppUrls.travelers}/$id', body: request.toJson());
    return UpdateTravelerResponseModel.fromJson(response);
  }
}
