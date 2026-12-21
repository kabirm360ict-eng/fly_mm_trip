import 'package:injectable/injectable.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/local_db/auth_db.dart';
import '../../../../core/network/api_client.dart';
import '../models/money_receipt_response_model.dart';

@LazySingleton()
class MoneyReceiptRemoteDataSource {
  final ApiClient _apiClient;
  final AuthLocalDB _authLocalDB;

  MoneyReceiptRemoteDataSource(this._apiClient, this._authLocalDB);

  Future<MoneyReceiptResponseModel> getMoneyReceipt() async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: AppUrls.getMoneyReceipt, tokenAuthorization: token);
    return MoneyReceiptResponseModel.fromJson(response);
  }
}
