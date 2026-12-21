import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../constant/app_values.dart';

AndroidOptions _getAndroidOptions() => const AndroidOptions();

@LazySingleton()
class AuthLocalDB {
  AuthLocalDB();

  static void Function(bool)? onAuthStatusChanged;

  // Storage & token
  static const String authKey = "authKey_${AppValues.appName}";

  static final storage = FlutterSecureStorage(aOptions: _getAndroidOptions());

  static String? tokenInstance;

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

  // Get token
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

  // Remove token
  Future<void> removeAll() async {
    tokenInstance = null;
    try {
      await storage.deleteAll();
    } catch (e) {
      debugPrint("Token remove failed: $e");
    }
    onAuthStatusChanged?.call(false);
    debugPrint("Token removed successfully");
  }
}
