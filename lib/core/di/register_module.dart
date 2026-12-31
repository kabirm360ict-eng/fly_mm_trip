import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../constant/app_urls.dart';

@module
abstract class RegisterModule {
  @lazySingleton
  Dio get dio {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppUrls.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
      ),
    );

    // Auto-decode JSON strings (from GitHub raw text/plain responses) to Map before logging
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            log(options.uri.toString(), name: 'FULL_URL');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (response.data is String) {
            final raw = (response.data as String).trim();
            if ((raw.startsWith('{') && raw.endsWith('}')) || (raw.startsWith('[') && raw.endsWith(']'))) {
              try {
                response.data = jsonDecode(raw);
              } catch (_) {}
            }
          }
          return handler.next(response);
        },
      ),
    );

    dio.interceptors.add(
      PrettyDioLogger(requestHeader: false, requestBody: true, responseBody: true, responseHeader: false, error: true, compact: true, maxWidth: 90),
    );
    return dio;
  }
}
