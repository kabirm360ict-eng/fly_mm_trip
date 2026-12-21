import 'package:injectable/injectable.dart';

import '../../../../core/constant/app_urls.dart';
import '../../../../core/local_db/auth_db.dart';
import '../../../../core/network/api_client.dart';
import '../models/invoice_details_response_model.dart';
import '../models/invoice_list_response_model.dart';

@LazySingleton()
class InvoiceRemoteDataSource {
  InvoiceRemoteDataSource(this._apiClient, this._authLocalDB);
  final ApiClient _apiClient;
  final AuthLocalDB _authLocalDB;

  Future<InvoiceListResponseModel> getInvoices() async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: AppUrls.invoiceUrl, tokenAuthorization: token);
    return InvoiceListResponseModel.fromJson(response);
  }

  Future<InvoiceDetailsResponseModel> getInvoiceDetails(dynamic id) async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(url: '${AppUrls.invoiceUrl}/$id', tokenAuthorization: token);
    return InvoiceDetailsResponseModel.fromJson(response);
  }
}
