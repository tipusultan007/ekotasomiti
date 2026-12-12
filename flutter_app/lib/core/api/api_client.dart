import 'package:dio/dio.dart';
import 'api_endpoints.dart';
import 'token_storage.dart';

class ApiClient {
  static const String _baseUrl = ApiEndpoints.baseUrl;

  late final Dio _dio;

  /// Called when an authenticated request returns 401 (token revoked/expired).
  void Function()? onUnauthorized;

  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Accept': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = TokenStorage.token;
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) {
        final path = error.requestOptions.path;
        if (error.response?.statusCode == 401 &&
            TokenStorage.token != null &&
            path != ApiEndpoints.login &&
            path != ApiEndpoints.logout) {
          onUnauthorized?.call();
        }
        handler.next(error);
      },
    ));
  }

  Dio get dio => _dio;

  Future<void> setToken(String token) => TokenStorage.save(token);

  Future<void> clearToken() => TokenStorage.clear();

  String? get token => TokenStorage.token;

  /// Tests whether the API server is currently reachable.
  Future<bool> checkReachability() async {
    try {
      final response = await _dio.get(
        ApiEndpoints.me,
        options: Options(
          receiveTimeout: const Duration(seconds: 6),
          sendTimeout: const Duration(seconds: 6),
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      // Any response under 500 (even 401 Unauthorized) means the host is reachable and online.
      return response.statusCode != null && response.statusCode! < 500;
    } catch (_) {
      return false;
    }
  }
}
