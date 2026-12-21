import 'package:injectable/injectable.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/local_db/auth_db.dart';
import '../../../../core/network/api_client.dart';
import '../models/change_password_request_model.dart';
import '../models/change_password_response_model.dart';
import '../models/forgot_password_request_model.dart';
import '../models/forgot_password_response_model.dart';
import '../models/match_otp_request_model.dart';
import '../models/match_otp_response_model.dart';
import '../models/sigin_in_response_model.dart';
import '../models/sign_in_request_model.dart';
import '../models/sign_up_response_model.dart';
import '../models/verify_otp_request_model.dart';
import '../models/verify_otp_response_model.dart';

@LazySingleton()
class AuthRemoteDataSource {
  final ApiClient _apiClient;
  // ignore: unused_field
  final AuthLocalDB _authLocalDB;

  AuthRemoteDataSource(this._apiClient, this._authLocalDB);

  // for sign in
  Future<SiginInResponseModel> signIn(SignInRequestModel signInRequestModel) async {
    final response = await _apiClient.post(url: AppUrls.signIn, body: signInRequestModel.toJson());
    return SiginInResponseModel.fromJson(response);
  }

  // for sign up
  Future<SignUpResponseModel> signUp(Map<String, dynamic> body, {Map<String, String>? files}) async {
    final response = await _apiClient.multiPartPost(url: AppUrls.signUp, body: body, files: files);
    return SignUpResponseModel.fromJson(response);
  }

  // for verify otp
  Future<VerifyOtpResponseModel> verifyOtp(VerifyOtpRequestModel request) async {
    final response = await _apiClient.post(url: AppUrls.verifyOtp, body: request.toJson());
    return VerifyOtpResponseModel.fromJson(response);
  }

  // for forgot password
  Future<ForgotPasswordResponseModel> forgotPassword(ForgotPasswordRequestModel request) async {
    final response = await _apiClient.post(url: AppUrls.forgotPassword, body: request.toJson());
    return ForgotPasswordResponseModel.fromJson(response);
  }

  // for match otp
  Future<MatchOtpResponseModel> matchOtp(MatchOtpRequestModel request) async {
    final response = await _apiClient.post(url: AppUrls.matchOtp, body: request.toJson());
    return MatchOtpResponseModel.fromJson(response);
  }

  // for change password
  Future<ChangePasswordResponseModel> changePassword(ChangePasswordRequestModel request) async {
    final response = await _apiClient.post(url: AppUrls.changePassword, body: request.toJson());
    return ChangePasswordResponseModel.fromJson(response);
  }
}
