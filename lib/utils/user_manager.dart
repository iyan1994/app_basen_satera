import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class UserManager {
  static const _key = 'user_json';

  static Future<void> saveUser(Map<String, dynamic> user) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_key, jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final sp = await SharedPreferences.getInstance();
    final s = sp.getString(_key);
    if (s == null) return null;
    return jsonDecode(s) as Map<String, dynamic>;
  }

  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_key);
  }
}
