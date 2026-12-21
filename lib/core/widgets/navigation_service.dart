import 'dart:convert';
import '../local_db/auth_db.dart';
import '../di/injection_container.dart';

class AuthService {
  static bool _isAuthenticated = false;

  static Future<void> init() async {
    try {
      final authDb = getIt<AuthLocalDB>();
      final token = await authDb.getToken();

      if (token != null && token.isNotEmpty) {
        if (_isTokenExpired(token)) {
          // টোকেনের মেয়াদ শেষ হয়ে থাকলে স্টোরেজ থেকে মুছে ফেলা হবে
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

    // রানটাইমে টোকেন এক্সপায়ার হয়েছে কিনা তা রিয়েল-টাইম চেক
    try {
      final token = AuthLocalDB.tokenInstance;
      if (token == null || token.isEmpty) {
        _isAuthenticated = false;
        return false;
      }

      if (_isTokenExpired(token)) {
        _isAuthenticated = false;
        getIt<AuthLocalDB>().removeAll();
        return false;
      }
    } catch (_) {}

    return true;
  }

  static Future<void> saveLoginSession(String token) async {
    await getIt<AuthLocalDB>().setToken(token);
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
