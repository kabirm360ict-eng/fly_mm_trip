import 'package:injectable/injectable.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/local_db/auth_db.dart';
import '../../../../core/network/api_client.dart';
import '../models/change_password_request_model.dart';
import '../models/change_password_response_model.dart';
import '../models/get_profile_model.dart';
import '../models/update_profile_model.dart';

@LazySingleton()
class ProfileRemoteDataSource {
  final ApiClient _apiClient;
  final AuthLocalDB _authLocalDB;

  ProfileRemoteDataSource(this._apiClient, this._authLocalDB);

  // get profile
  Future<GetProfileResponseModel> getProfile() async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: AppUrls.getProfile, tokenAuthorization: token);
    return GetProfileResponseModel.fromJson(response);
  }

  // update profile
  Future<UpdateProfileResponseModel> updateProfile(Map<String, dynamic> body, {Map<String, String>? files}) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.multiPartPatch(url: AppUrls.getProfile, tokenAuthorization: token, body: body, files: files);
    return UpdateProfileResponseModel.fromJson(response);
  }

  // for change password
  Future<ChangePasswordResponseModel> changePassword(ChangePasswordRequestModel changePasswordRequestModel) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.post(
      url: AppUrls.changePasswordacc,
      tokenAuthorization: token,
      body: changePasswordRequestModel.toJson(),
    );
    return ChangePasswordResponseModel.fromJson(response);
  }
}
