import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constant/app_urls.dart';
import 'app_exception_message.dart';
import 'failures.dart';

class ServerException implements Exception {
  final String message;
  ServerException({required this.message});
}

Failure handleException(dynamic e, StackTrace stackTrace) {
  if (kDebugMode) {
    print("=" * 30);
    print("error: $e");
    print("stackTrace: $stackTrace");
    print("=" * 30);
  }

  if (e is FormatException) {
    return ApiFailure(AppExceptionMessage.format);
  } else if (e is DioException) {
    if (e.type == DioExceptionType.connectionError ||
        e.error is SocketException) {
      return ApiFailure(AppExceptionMessage.socket);
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return ApiFailure(AppExceptionMessage.timeout);
    }

    if (e.response != null && e.response?.data != null) {
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        final message = data['message'];
        if (message != null && message.toString().isNotEmpty) {
          return ApiFailure(message.toString());
        }
      }
    }
    return ApiFailure(AppExceptionMessage.unknown);
  } else if (e is TypeError) {
    return ApiFailure(AppExceptionMessage.type);
  } else if (e is TimeoutException) {
    return ApiFailure(AppExceptionMessage.timeout);
  } else if (e is SocketException) {
    return ApiFailure(AppExceptionMessage.socket);
  } else if (e is ServerException) {
    return ApiFailure(isLive ? AppExceptionMessage.unknown : e.message);
  } else {
    return ApiFailure(AppExceptionMessage.unknown);
  }
}
