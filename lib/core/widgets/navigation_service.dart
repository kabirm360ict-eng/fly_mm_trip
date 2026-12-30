import 'dart:convert';
import '../local_db/auth_db.dart';
import '../di/injection_container.dart';

class AuthService {
  static bool _isAuthenticated = false;

  static Future<void> init() async {
    try {
      final authDb = getIt<AuthLocalDB>();
      final token = await authDb.getToken();
      final refreshToken = await authDb.getRefreshToken();
      // Ensure expiry cache is warm
      await authDb.getExpiresAt();

      if (token != null && token.isNotEmpty) {
        final hasRefreshToken = refreshToken != null && refreshToken.isNotEmpty;
        if (_isTokenExpired(token) && !hasRefreshToken) {
          // No refresh token available and access token is expired
          await authDb.removeAll();
          _isAuthenticated = false;
        } else {
          _isAuthenticated = true;
        }
      } else {
        _isAuthenticated = false;
      }

      // লিসেনার রেজিস্টার রাখা
      AuthLocalDB.onAuthStatusChanged = (bool isLoggedIn) {
        _isAuthenticated = isLoggedIn;
      };
    } catch (e) {
      _isAuthenticated = false;
    }
  }

  static bool get isLoggedIn {
    if (!_isAuthenticated) return false;

    try {
      final token = AuthLocalDB.tokenInstance;
      final refreshToken = AuthLocalDB.refreshTokenInstance;
      final hasRefreshToken = refreshToken != null && refreshToken.isNotEmpty;

      if (token == null || token.isEmpty) {
        if (hasRefreshToken) return true;
        _isAuthenticated = false;
        return false;
      }

      // Only log out on expired access token if there is NO refresh token
      if (_isTokenExpired(token) && !hasRefreshToken) {
        _isAuthenticated = false;
        getIt<AuthLocalDB>().removeAll();
        return false;
      }
    } catch (_) {}

    return true;
  }

  static Future<void> saveLoginSession(
    String token, {
    String? refreshToken,
    int? expiresIn,
  }) async {
    await getIt<AuthLocalDB>().saveSession(
      accessToken: token,
      refreshToken: refreshToken,
      expiresIn: expiresIn,
    );
  }

  static Future<void> logout() async {
    await getIt<AuthLocalDB>().removeAll();
  }

  /// JWT টোকেনের payload ডিকোড করে exp (মেয়াদ) যাচাই করার হেল্পার
  static bool _isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return false;

      final normalized = base64.normalize(parts[1]);
      final payloadString = utf8.decode(base64Url.decode(normalized));
      final payload = jsonDecode(payloadString);

      if (payload is Map<String, dynamic> && payload.containsKey('exp')) {
        final expValue = payload['exp'];
        int? exp;
        if (expValue is int) {
          exp = expValue;
        } else if (expValue is num) {
          exp = expValue.toInt();
        } else if (expValue is String) {
          exp = int.tryParse(expValue);
        }

        if (exp != null) {
          final expiryDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
          return DateTime.now().isAfter(expiryDate);
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
