import 'package:injectable/injectable.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/local_db/auth_db.dart';
import '../../../../core/network/api_client.dart';
import '../models/bank_details_response_model.dart';
import '../models/manual_bank_transfer_list_response_model.dart';
import '../models/manual_bank_transfer_response_model.dart';

@LazySingleton()
class ManualBankTransferRemoteDataSource {
  final ApiClient _apiClient;
  final AuthLocalDB _authLocalDB;

  ManualBankTransferRemoteDataSource(this._apiClient, this._authLocalDB);

  Future<ManualBankTransferResponseModel> submitManualBankTransfer({
    required String invoiceId,
    required String amount,
    required String bankName,
    String? accountNumber,
    String? accountName,
    String? transferDate,
    required String receiptFilePath,
  }) async {
    final token = await _authLocalDB.getToken();
    String? formattedTransferDate = transferDate;
    if (formattedTransferDate != null && formattedTransferDate.isNotEmpty) {
      if (formattedTransferDate.contains('/')) {
        final parts = formattedTransferDate.split('/');
        if (parts.length == 3) {
          formattedTransferDate = '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
        }
      }
    }

    final Map<String, dynamic> body = {'invoice_id': invoiceId, 'amount': amount, 'bank_name': bankName};
    if (accountNumber != null && accountNumber.isNotEmpty) {
      body['account_number'] = accountNumber.replaceAll(' ', '').trim();
    }
    if (accountName != null && accountName.isNotEmpty) {
      body['account_name'] = accountName.trim();
    }
    if (formattedTransferDate != null && formattedTransferDate.isNotEmpty) {
      body['transfer_date'] = formattedTransferDate;
    }

    final response = await _apiClient.multiPartPost(
      url: AppUrls.manualBankTransfer,
      tokenAuthorization: token,
      body: body,
      files: {'invoice_copy': receiptFilePath},
    );

    if (response is Map<String, dynamic>) {
      return ManualBankTransferResponseModel.fromJson(response);
    }
    return const ManualBankTransferResponseModel(success: true, message: 'Transfer submitted successfully');
  }

  Future<ManualBankTransferListResponseModel> getManualBankTransferList() async {
    final token = await _authLocalDB.getToken();
    final response = await _apiClient.get(
      url: AppUrls.manualBankTransfer,
      tokenAuthorization: token,
    );
    return ManualBankTransferListResponseModel.fromJson(response);
  }

  Future<BankDetailsResponseModel> getBankDetails() async {
    final response = await _apiClient.get(url: AppUrls.bankDetails);
    return BankDetailsResponseModel.fromJson(response);
  }
}
