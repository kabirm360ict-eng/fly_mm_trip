import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../app/app.dart';
import '../../app/routes/app_routes.dart';
import '../constant/app_urls.dart';
import '../local_db/auth_db.dart';
import 'package:flutter/material.dart';
import '../widgets/app_show_message.dart';

@LazySingleton()
class ApiClient {
  final Dio _dio;

  ApiClient(this._dio) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final isExternal = options.path.startsWith('http://') || options.path.startsWith('https://');
          final isInternalApi = !isExternal || options.path.startsWith(AppUrls.baseUrl);

          if (isInternalApi && !options.headers.containsKey('Authorization')) {
            final authDb = AuthLocalDB();
            final token = await authDb.getToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          final isExternal = e.requestOptions.path.startsWith('http://') || e.requestOptions.path.startsWith('https://');
          final isInternalApi = !isExternal || e.requestOptions.path.startsWith(AppUrls.baseUrl);

          if (isInternalApi && e.response?.statusCode == 401) {
            final authDb = AuthLocalDB();
            final token = await authDb.getToken();

            if (token != null && token.isNotEmpty) {
              await authDb.removeAll();
              final context = MyApp.navigatorKey.currentContext;
              if (context != null && context.mounted) {
                AppShowMessage.snackbar(context, "Session expired. Please log in again.", isError: true);
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.signIn, (route) => false);
              }
            }
          }
          return handler.next(e);
        },
      ),
    );
  }

  //for get
  Future<dynamic> get({required String url, String? tokenAuthorization, Map<String, dynamic>? queryParams}) async {
    final options = _buildOptions(tokenAuthorization: tokenAuthorization);

    final response = await _dio.get(url, queryParameters: queryParams, options: options);
    return response.data;
  }

  //for post
  Future<dynamic> post({
    required String url,
    String? tokenAuthorization,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParams,
  }) async {
    final options = _buildOptions(tokenAuthorization: tokenAuthorization);

    final response = await _dio.post(url, data: body, queryParameters: queryParams, options: options);
    return response.data;
  }

  //for patch
  Future<dynamic> patch({required String url, String? tokenAuthorization, Map<String, dynamic>? body}) async {
    final options = _buildOptions(tokenAuthorization: tokenAuthorization);

    final response = await _dio.patch(url, data: body, options: options);
    return response.data;
  }

  //for delete
  Future<dynamic> delete({required String url, String? tokenAuthorization, Map<String, dynamic>? body}) async {
    final options = _buildOptions(tokenAuthorization: tokenAuthorization);

    final response = await _dio.delete(url, data: body, options: options);
    return response.data;
  }

  Future<dynamic> multiPartPost({
    required String url,
    String? tokenAuthorization,
    Map<String, dynamic>? body,
    Map<String, String>? files,
  }) async {
    final options = _buildOptions(tokenAuthorization: tokenAuthorization, isMultipart: true);
    final formData = FormData();

    if (body != null) {
      formData.fields.addAll(body.entries.map((e) => MapEntry(e.key, e.value.toString())));
    }
    if (files != null) {
      for (final file in files.entries) {
        formData.files.add(MapEntry(file.key, MultipartFile.fromFileSync(file.value, filename: file.value.split('/').last)));
      }
    }
    final response = await _dio.post(url, data: formData, options: options);
    return response.data;
  }

  Future<dynamic> multiPartPatch({
    required String url,
    String? tokenAuthorization,
    Map<String, dynamic>? body,
    Map<String, String>? files,
  }) async {
    final options = _buildOptions(tokenAuthorization: tokenAuthorization, isMultipart: true);
    final formData = FormData();

    if (body != null) {
      formData.fields.addAll(body.entries.map((e) => MapEntry(e.key, e.value.toString())));
    }
    if (files != null) {
      for (final file in files.entries) {
        formData.files.add(MapEntry(file.key, MultipartFile.fromFileSync(file.value, filename: file.value.split('/').last)));
      }
    }
    final response = await _dio.patch(url, data: formData, options: options);
    return response.data;
  }

  Options _buildOptions({String? tokenAuthorization, bool isMultipart = false}) {
    return Options(
      headers: {
        if (!isMultipart) 'Content-Type': 'application/json',
        if (isMultipart) 'Content-Type': 'multipart/form-data',
        if (tokenAuthorization != null) 'Authorization': 'Bearer $tokenAuthorization',
      },
    );
  }
}
