import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../app/app.dart';
import '../../app/routes/app_routes.dart';
import '../constant/app_urls.dart';
import '../local_db/auth_db.dart';
import '../widgets/app_show_message.dart';

@LazySingleton()
class ApiClient {
  final Dio _dio;
  final AuthLocalDB _authDb = AuthLocalDB();

  Completer<_RefreshResult>? _refreshCompleter;
  bool _isRedirectingToSignIn = false;

  static const Set<String> _authExemptPaths = {
    AppUrls.signIn,
    AppUrls.refreshToken,
    AppUrls.signUp,
    AppUrls.verifyOtp,
    AppUrls.forgotPassword,
    AppUrls.matchOtp,
    AppUrls.changePassword,
  };

  ApiClient(this._dio) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final isInternal = _isInternalApi(options.path);
          final isAuthExempt = _isAuthExemptPath(options.path);

          if (isInternal && !isAuthExempt) {
            final refreshToken = await _authDb.getRefreshToken();
            final isExpiring = await _authDb.isAccessTokenExpiredOrNearExpiry();

            // Proactively refresh if access token is expired or about to expire
            if (isExpiring && refreshToken != null && refreshToken.isNotEmpty) {
              await _refreshAccessToken();
            }

            final token = await _authDb.getToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          final requestOptions = e.requestOptions;
          final isInternal = _isInternalApi(requestOptions.path);
          final isAuthExempt = _isAuthExemptPath(requestOptions.path);
          final isRetry = requestOptions.extra['isRetry'] == true;

          if (isInternal && !isAuthExempt && e.response?.statusCode == 401 && !isRetry) {
            final refreshToken = await _authDb.getRefreshToken();

            if (refreshToken != null && refreshToken.isNotEmpty) {
              final result = await _refreshAccessToken();

              if (result.token != null && result.token!.isNotEmpty) {
                try {
                  final retryOptions = requestOptions.copyWith(
                    headers: {
                      ...requestOptions.headers,
                      'Authorization': 'Bearer ${result.token}',
                    },
                    extra: {
                      ...requestOptions.extra,
                      'isRetry': true,
                    },
                  );
                  final retryResponse = await _dio.fetch(retryOptions);
                  return handler.resolve(retryResponse);
                } on DioException catch (retryError) {
                  return handler.next(retryError);
                }
              }

              // Only force logout when refresh token is rejected by server
              if (result.shouldLogout) {
                await _forceLogout();
              }
              return handler.next(e);
            }

            // No refresh token stored — fall back to logout if access token existed
            final token = await _authDb.getToken();
            if (token != null && token.isNotEmpty) {
              await _forceLogout();
            }
          }
          return handler.next(e);
        },
      ),
    );
  }

  bool _isInternalApi(String path) {
    final isExternal = path.startsWith('http://') || path.startsWith('https://');
    return !isExternal || path.startsWith(AppUrls.baseUrl);
  }

  bool _isAuthExemptPath(String path) {
    return _authExemptPaths.any((exempt) => path.endsWith(exempt) || path.contains(exempt));
  }

  Future<_RefreshResult> _refreshAccessToken() async {
    // Wait for an in-flight refresh so concurrent 401s only trigger one API call
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final completer = Completer<_RefreshResult>();
    _refreshCompleter = completer;

    try {
      final currentRefreshToken = await _authDb.getRefreshToken();
      if (currentRefreshToken == null || currentRefreshToken.isEmpty) {
        const result = _RefreshResult(token: null, shouldLogout: true);
        debugPrint("Token refresh skipped: no refresh_token stored");
        completer.complete(result);
        return result;
      }

      debugPrint("Refreshing access token via ${AppUrls.refreshToken}...");

      // Use a bare Dio instance so this call bypasses interceptors
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: AppUrls.baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
          headers: {'Content-Type': 'application/json'},
        ),
      );

      final response = await refreshDio.post(
        AppUrls.refreshToken,
        data: {'refresh_token': currentRefreshToken},
      );

      final data = response.data;
      if (data is Map<String, dynamic> && data['success'] == true) {
        final newAccessToken = (data['access_token'] ?? data['token'])?.toString();
        final newRefreshToken = data['refresh_token']?.toString();
        final newExpiresIn = (data['expires_in'] as num?)?.toInt();

        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          await _authDb.saveSession(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken ?? currentRefreshToken,
            expiresIn: newExpiresIn,
          );
          _isRedirectingToSignIn = false;
          debugPrint("Token refreshed successfully (expires_in: $newExpiresIn)");
          final result = _RefreshResult(token: newAccessToken, shouldLogout: false);
          completer.complete(result);
          return result;
        }
      }

      debugPrint("Token refresh rejected: unexpected response $data");
      const result = _RefreshResult(token: null, shouldLogout: true);
      completer.complete(result);
      return result;
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final isAuthRejection = statusCode == 401 || statusCode == 403 || statusCode == 400;
      debugPrint("Token refresh failed (${statusCode ?? 'network'}): ${e.response?.data ?? e.message}");
      final result = _RefreshResult(token: null, shouldLogout: isAuthRejection);
      completer.complete(result);
      return result;
    } catch (e) {
      debugPrint("Token refresh unexpected error: $e");
      const result = _RefreshResult(token: null, shouldLogout: false);
      completer.complete(result);
      return result;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<void> _forceLogout() async {
    await _authDb.removeAll();
    if (_isRedirectingToSignIn) return;
    _isRedirectingToSignIn = true;

    final context = MyApp.navigatorKey.currentContext;
    if (context != null && context.mounted) {
      AppShowMessage.snackbar(context, "Session expired. Please log in again.", isError: true);
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.signIn, (route) => false);
    }
    Future.delayed(const Duration(seconds: 2), () {
      _isRedirectingToSignIn = false;
    });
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

class _RefreshResult {
  final String? token;
  final bool shouldLogout;

  const _RefreshResult({required this.token, required this.shouldLogout});
}