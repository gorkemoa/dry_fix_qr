import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_exception.dart';
import '../../app/api_constants.dart';
import '../utils/logger.dart';
import '../utils/navigation_service.dart';
import '../storage/storage_manager.dart';
import '../../views/login/login_view.dart';

class ApiClient {
  late final Dio _dio;
  bool _isRedirecting = false;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Accept': 'application/json'},
      ),
    );

    // Add interceptor for global 401 handling
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401 && !_isRedirecting) {
            _isRedirecting = true;
            Logger.error(
              'UNAUTHORIZED (401)',
              'Session expired, redirecting to login',
            );

            // Clear local data
            await StorageManager.deleteToken();
            clearToken();

            // Navigate to login
            NavigationService.navigateToWidget(const LoginView());

            _isRedirecting = false;
          }
          return handler.next(e);
        },
      ),
    );
  }

  void setToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
    Logger.info('Token updated in ApiClient');
  }

  void clearToken() {
    _dio.options.headers.remove('Authorization');
    Logger.info('Token cleared in ApiClient');
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    Logger.request('GET', path, queryParameters);
    try {
      final response = await _dio.get(path, queryParameters: queryParameters);
      Logger.response(path, response.data);
      return response.data;
    } on DioException catch (e) {
      final error = _handleDioError(e);
      Logger.error('GET FAILED: $path', error.message, e.stackTrace);
      throw error;
    }
  }

  Future<dynamic> post(String path, {dynamic data}) async {
    Logger.request('POST', path, data);
    try {
      final response = await _dio.post(path, data: data);
      Logger.response(path, response.data);
      return response.data;
    } on DioException catch (e) {
      final error = _handleDioError(e);
      Logger.error('POST FAILED: $path', error.message, e.stackTrace);
      throw error;
    }
  }

  Future<dynamic> put(String path, {dynamic data}) async {
    Logger.request('PUT', path, data);
    try {
      final response = await _dio.put(path, data: data);
      Logger.response(path, response.data);
      return response.data;
    } on DioException catch (e) {
      final error = _handleDioError(e);
      Logger.error('PUT FAILED: $path', error.message, e.stackTrace);
      throw error;
    }
  }

  Future<dynamic> delete(String path, {dynamic data}) async {
    Logger.request('DELETE', path, data);
    try {
      final response = await _dio.delete(path, data: data);
      Logger.response(path, response.data);
      return response.data;
    } on DioException catch (e) {
      final error = _handleDioError(e);
      Logger.error('DELETE FAILED: $path', error.message, e.stackTrace);
      throw error;
    }
  }

  ApiException _handleDioError(DioException error) {
    if (error.response != null) {
      String message = 'Unknown error';
      if (error.response?.data is Map &&
          (error.response?.data as Map).containsKey('message')) {
        message = error.response?.data['message'];
      }
      return ApiException(message, statusCode: error.response?.statusCode);
    } else {
      // Cevap yoksa asıl sebep çoğu zaman `error.error` içindedir;
      // `error.message` boş (null) kalabilir.
      final cause =
          '${error.type.name}: ${error.error ?? error.message ?? 'sebep yok'} '
          '(${error.requestOptions.path})';
      Logger.error('NETWORK ERROR', cause);
      debugPrint('NETWORK ERROR $cause');

      return ApiException(_networkErrorMessage(error.type));
    }
  }

  String _networkErrorMessage(DioExceptionType type) {
    switch (type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Sunucu zamanında cevap vermedi. Lütfen tekrar deneyin.';
      case DioExceptionType.connectionError:
        return 'Sunucuya bağlanılamadı. İnternet bağlantınızı kontrol edin.';
      case DioExceptionType.badCertificate:
        return 'Güvenli bağlantı kurulamadı.';
      default:
        return 'Beklenmeyen bir bağlantı hatası oluştu. Lütfen tekrar deneyin.';
    }
  }
}
