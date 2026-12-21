import 'package:injectable/injectable.dart';
import 'package:fly_mm_trip/features/visa/data/model/create_visa_application_response_model.dart';
import 'package:fly_mm_trip/features/visa/data/model/get_visa_list_response_model.dart';
import 'package:fly_mm_trip/features/visa/data/model/single_visa_response_model.dart';
import 'package:fly_mm_trip/features/visa/data/model/visa_country_response_model.dart';
import 'package:fly_mm_trip/features/visa/data/model/visa_type_response_model.dart';
import 'package:fly_mm_trip/features/visa/data/model/get_city_response_model.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/network/api_client.dart';
import '../model/visa_application_details_response_model.dart';
import '../model/visa_application_list_response_model.dart';

@LazySingleton()
class VisaRemoteDataSource {
  final ApiClient _apiClient;

  VisaRemoteDataSource(this._apiClient);

  Future<VisaCountryResponseModel> getVisaCountries({int skip = 0, int limit = 50}) async {
    final response = await _apiClient.get(url: AppUrls.visaCountry, queryParams: {'skip': skip.toString(), 'limit': limit.toString()});
    return VisaCountryResponseModel.fromJson(response);
  }

  Future<VisaTypeResponseModel> getVisaTypes() async {
    final response = await _apiClient.get(url: AppUrls.visaType);
    return VisaTypeResponseModel.fromJson(response);
  }

  Future<GetVisaListResponseModel> getVisaList({required String countryId, required String visaType}) async {
    final Map<String, dynamic> queryParams = {};
    if (countryId.isNotEmpty) {
      queryParams['country_id'] = countryId;
    }
    if (visaType.isNotEmpty) {
      queryParams['visa_type'] = visaType;
    }
    final response = await _apiClient.get(url: AppUrls.getVisaList, queryParams: queryParams.isNotEmpty ? queryParams : null);
    return GetVisaListResponseModel.fromJson(response);
  }

  Future<SingleVisaListResponseModel> getSingleVisa({required String id}) async {
    final response = await _apiClient.get(url: '${AppUrls.getVisaList}/$id');
    return SingleVisaListResponseModel.fromJson(response);
  }

  Future<CreateVisaApplicationResponseModel> createVisaApplication({required Map<String, dynamic> body, required Map<String, String> files}) async {
    final response = await _apiClient.multiPartPost(url: AppUrls.createVisaApplication, body: body, files: files);
    return CreateVisaApplicationResponseModel.fromJson(response);
  }

  Future<GetCityResponseModel> getCityList({String? countryId}) async {
    final queryParams = countryId != null ? {'country_id': countryId} : null;
    final response = await _apiClient.get(url: AppUrls.city, queryParams: queryParams);
    return GetCityResponseModel.fromJson(response);
  }

  Future<VisaApplicationListResponseModel> getVisaApplicationList() async {
    final response = await _apiClient.get(url: AppUrls.createVisaApplication);
    return VisaApplicationListResponseModel.fromJson(response);
  }

  Future<VisaApplicationDetailsResponseModel> getVisaApplicationDetails({required String id}) async {
    final response = await _apiClient.get(url: '${AppUrls.createVisaApplication}/$id');
    return VisaApplicationDetailsResponseModel.fromJson(response);
  }
}
