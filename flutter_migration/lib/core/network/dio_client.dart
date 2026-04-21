import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../app/routes/app_routes.dart';
import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import 'app_exception.dart';

class DioClient {
  DioClient(this._tokenStorage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _tokenStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final statusCode = error.response?.statusCode;
          final message = (error.response?.data is Map<String, dynamic>)
              ? (error.response?.data['message'] as String? ??
                  error.message ??
                  'Terjadi kesalahan')
              : (error.message ?? 'Terjadi kesalahan');

          if (statusCode == 401) {
            await _tokenStorage.clearToken();
            if (Get.currentRoute != AppRoutes.login) {
              Get.offAllNamed(AppRoutes.login);
            }
          }

          handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              response: error.response,
              type: error.type,
              error: AppException(message, statusCode: statusCode),
            ),
          );
        },
      ),
    );
  }

  late final Dio _dio;
  final TokenStorage _tokenStorage;

  Dio get client => _dio;
}
