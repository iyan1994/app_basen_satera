import 'package:shared_preferences/shared_preferences.dart';

class TokenManager {
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  static Future<void> saveTokens(String accessToken, String refreshToken) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_accessKey, accessToken);
    await sp.setString(_refreshKey, refreshToken);
  }

  static Future<String?> getAccessToken() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_accessKey);
  }

  static Future<String?> getRefreshToken() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_refreshKey);
  }

  // ✅ alias biar kode lama masih jalan
  static Future<String?> getToken() => getAccessToken();

  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_accessKey);
    await sp.remove(_refreshKey);
  }
}
