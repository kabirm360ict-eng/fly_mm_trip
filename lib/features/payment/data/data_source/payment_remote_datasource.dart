import 'package:injectable/injectable.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/local_db/auth_db.dart';
import '../models/ssl_payment_response_model.dart';

@LazySingleton()
class PaymentRemoteDataSource {
  PaymentRemoteDataSource(this._apiClient, this._authLocalDB);
  final ApiClient _apiClient;
  final AuthLocalDB _authLocalDB;

  Future<SslPaymentResponseModel> sslPayment(String invoiceId) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.post(url: "${AppUrls.sslPayment}/$invoiceId", tokenAuthorization: token);
    return SslPaymentResponseModel.fromJson(response);
  }
}
