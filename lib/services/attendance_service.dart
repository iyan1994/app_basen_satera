import 'package:dio/dio.dart';
import 'dart:io';
import 'api_client.dart';

class AttendanceService {
  final Dio _dio = ApiClient().dio;

  Future<Response> checkIn({
    required File photoFile,
    required String location,
  }) async {
    final parts = location.split(',');
    if (parts.length != 2) {
      throw Exception('Format lokasi tidak valid: $location');
    }

    final formData = FormData.fromMap({
      'photo': await MultipartFile.fromFile(photoFile.path),
      'latitude': double.tryParse(parts[0]) ?? 0.0,
      'longitude': double.tryParse(parts[1]) ?? 0.0,
    });

    try {
      return await _dio.post('/attendance/checkin', data: formData);
    } on DioException catch (e) {
      if (e.response != null) {
        // Kalau Laravel kirim message error, tetap kembalikan responsenya
        return e.response!;
      } else {
        rethrow; // error jaringan / timeout dll
      }
    }
  }

  Future<Response> checkOut({
    required File photoFile,
    required String location,
  }) async {
    final parts = location.split(',');
    if (parts.length != 2) {
      throw Exception('Format lokasi tidak valid: $location');
    }

    final formData = FormData.fromMap({
      'photo': await MultipartFile.fromFile(photoFile.path),
      'latitude': double.tryParse(parts[0]) ?? 0.0,
      'longitude': double.tryParse(parts[1]) ?? 0.0,
    });

    try {
      return await _dio.post('/attendance/checkout', data: formData);
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response!;
      } else {
        rethrow;
      }
    }
  }

  Future<Response> getHistory() async {
    try {
      return await _dio.get('/attendance/history');
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response!;
      } else {
        rethrow;
      }
    }
  }
}
