import 'package:dio/dio.dart';
import '../config/env.dart';
import '../storage/secure_storage_service.dart';

class DioProvider {
  static Dio? _dio;

  static Dio get dio {
    if (_dio == null) {
      _dio = Dio(
        BaseOptions(
          baseUrl: Env.baseUrl,
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 3),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      
      // Add interceptors if needed (e.g., for logging or token management)
      _dio!.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
      ));

      _dio!.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorageService.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ));
    }
    return _dio!;
  }
}
