import 'dart:async';
import 'package:dio/dio.dart';
import '../config.dart';
import '../utils/token_manager.dart';
import '../main.dart'; // navigatorKey

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late Dio dio;

  ApiClient._internal() {
    final baseOptions = BaseOptions(
      baseUrl: Config.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      contentType: 'application/json',
    );

    dio = Dio(baseOptions);

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await TokenManager.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        options.headers['Accept'] = 'application/json';
        return handler.next(options);
      },
      onError: (error, handler) async {
        final response = error.response;
        final requestPath = error.requestOptions.path;

        // Kalau token expired (401) tapi bukan endpoint refresh
        if (response?.statusCode == 401 &&
            !requestPath.contains('/auth/refresh')) {
          final refreshed = await _tryRefreshToken();

          if (refreshed) {
            // Ulangi request sebelumnya dengan token baru
            final newToken = await TokenManager.getToken();
            error.requestOptions.headers['Authorization'] = 'Bearer $newToken';
            final clonedRequest = await dio.fetch(error.requestOptions);
            return handler.resolve(clonedRequest);
          } else {
            // Refresh gagal -> logout
            await TokenManager.clear();
            navigatorKey.currentState
                ?.pushNamedAndRemoveUntil('/login', (route) => false);
          }
        }

        return handler.next(error);
      },
    ));

    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }

  /// Coba refresh token dari backend Laravel
  Future<bool> _tryRefreshToken() async {
  try {
    final refreshToken = await TokenManager.getRefreshToken();
    if (refreshToken == null) return false;

    final res = await dio.post(
      '/auth/refresh',
      options: Options(headers: {'Authorization': 'Bearer $refreshToken'}),
    );

    if (res.statusCode == 200 && res.data['access_token'] != null) {
      await TokenManager.saveTokens(res.data['access_token'], refreshToken);
      return true;
    }
  } catch (e) {
    print('Gagal refresh token: $e');
  }
  return false;
}

}
