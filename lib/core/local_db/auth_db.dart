import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../constant/app_values.dart';

AndroidOptions _getAndroidOptions() => const AndroidOptions();

@LazySingleton()
class AuthLocalDB {
  AuthLocalDB();

  static void Function(bool)? onAuthStatusChanged;

  // Storage & tokens
  static const String authKey = "authKey_${AppValues.appName}";
  static const String refreshTokenKey = "refreshTokenKey_${AppValues.appName}";
  static const String expiresAtKey = "expiresAtKey_${AppValues.appName}";

  static final storage = FlutterSecureStorage(aOptions: _getAndroidOptions());

  static String? tokenInstance;
  static String? refreshTokenInstance;
  static int? expiresAtInstance;

  // Save full session (access token, refresh token, expires_in in seconds)
  Future<void> saveSession({
    required String accessToken,
    String? refreshToken,
    int? expiresIn,
  }) async {
    try {
      tokenInstance = accessToken;
      await storage.write(key: authKey, value: accessToken);

      if (refreshToken != null && refreshToken.isNotEmpty) {
        refreshTokenInstance = refreshToken;
        await storage.write(key: refreshTokenKey, value: refreshToken);
      }

      if (expiresIn != null && expiresIn > 0) {
        final expiresAt = DateTime.now()
            .add(Duration(seconds: expiresIn))
            .millisecondsSinceEpoch;
        expiresAtInstance = expiresAt;
        await storage.write(key: expiresAtKey, value: expiresAt.toString());
      }

      onAuthStatusChanged?.call(true);
      debugPrint("Session saved successfully");
    } catch (e) {
      debugPrint("Session save failed: $e");
    }
  }

  // Set token
  Future<void> setToken(String token) async {
    try {
      tokenInstance = token;
      await storage.write(key: authKey, value: token);
      onAuthStatusChanged?.call(true);
      debugPrint("Token set successfully");
    } catch (e) {
      debugPrint("Token set failed: $e");
    }
  }

  // Get access token
  Future<String?> getToken() async {
    try {
      if (tokenInstance != null) return tokenInstance;

      final token = await storage.read(key: authKey);
      tokenInstance = token;
      return token;
    } catch (e) {
      debugPrint("Token get failed: $e");
      return null;
    }
  }

  // Get refresh token
  Future<String?> getRefreshToken() async {
    try {
      if (refreshTokenInstance != null) return refreshTokenInstance;

      final refreshToken = await storage.read(key: refreshTokenKey);
      refreshTokenInstance = refreshToken;
      return refreshToken;
    } catch (e) {
      debugPrint("Refresh token get failed: $e");
      return null;
    }
  }

  // Get expiry timestamp (epoch ms)
  Future<int?> getExpiresAt() async {
    try {
      if (expiresAtInstance != null) return expiresAtInstance;

      final raw = await storage.read(key: expiresAtKey);
      if (raw == null) return null;
      final parsed = int.tryParse(raw);
      expiresAtInstance = parsed;
      return parsed;
    } catch (e) {
      debugPrint("ExpiresAt get failed: $e");
      return null;
    }
  }

  // Check if access token is expired or about to expire within bufferSeconds
  Future<bool> isAccessTokenExpiredOrNearExpiry({int bufferSeconds = 30}) async {
    final expiresAt = await getExpiresAt();
    if (expiresAt == null) return false;
    final threshold = DateTime.now()
        .add(Duration(seconds: bufferSeconds))
        .millisecondsSinceEpoch;
    return threshold >= expiresAt;
  }

  // Remove all tokens
  Future<void> removeAll() async {
    tokenInstance = null;
    refreshTokenInstance = null;
    expiresAtInstance = null;
    try {
      await storage.deleteAll();
    } catch (e) {
      debugPrint("Token remove failed: $e");
    }
    onAuthStatusChanged?.call(false);
    debugPrint("Token removed successfully");
  }
}
