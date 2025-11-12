import 'package:dio/dio.dart';
import '../utils/user_manager.dart';
import 'api_client.dart';
import '../utils/token_manager.dart';

class AuthService {
  final Dio dio = ApiClient().dio;

  Future<void> login(String email, String password) async {
    final res = await dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });

    if (res.statusCode == 200) {
      final user = res.data['user'];
      final accessToken = res.data['access_token'];
      final refreshToken = res.data['refresh_token'];
      if (accessToken != null && refreshToken != null) {
        await TokenManager.saveTokens(accessToken, refreshToken);
      }

      if (user != null) {
        await UserManager.saveUser(user);
      }
    } else {
      throw Exception('Login gagal');
    }
  }

  Future<void> logout() async {
    try {
      await dio.post('/auth/logout');
    } catch (_) {}
    await TokenManager.clear();
    await UserManager.clear();
  }

  Future<Response> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    final data = {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
      'newPassword_confirmation': newPasswordConfirmation,
    };
    return await dio.post('/auth/change-password', data: data);
  }
}
