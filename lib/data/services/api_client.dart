import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'storage_service.dart';
import '../../core/constants/api.dart';

class ApiException implements Exception {
  final int    statusCode;
  final String code;
  final String message;
  final Map<String, dynamic>? fields;
  ApiException({required this.statusCode, required this.code,
    required this.message, this.fields});
  @override String toString() => message;
}

class ApiClient {
  static final Dio _dio = _build();

  static Dio _build() {
    final dio = Dio(BaseOptions(
      baseUrl:         Api.baseUrl,
      connectTimeout:  const Duration(seconds: 15),
      receiveTimeout:  const Duration(seconds: 15),
      responseType:    ResponseType.json,
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await StorageService.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        // ดึง locale จาก easy_localization — fallback ไทย
        try {
          final locale = EasyLocalization.of(
              _navigatorKey.currentContext!)?.currentLocale;
          options.headers['Accept-Language'] = locale?.languageCode ?? 'th';
        } catch (_) {
          options.headers['Accept-Language'] = 'th';
        }
        handler.next(options);
      },
      onError: (err, handler) async {
        if (err.response?.statusCode == 401) {
          final refreshed = await _tryRefresh();
          if (refreshed) {
            final token = await StorageService.getAccessToken();
            err.requestOptions.headers['Authorization'] = 'Bearer $token';
            final retry = await _dio.fetch(err.requestOptions);
            return handler.resolve(retry);
          }
        }
        handler.next(err);
      },
    ));
    return dio;
  }

  // NavigatorKey เพื่อดึง context (ต้องตั้งใน app.dart)
  static late dynamic _navigatorKey;
  static void setNavigatorKey(dynamic key) => _navigatorKey = key;

  static bool _refreshing = false;
  static Future<bool> _tryRefresh() async {
    if (_refreshing) return false;
    _refreshing = true;
    try {
      final rt = await StorageService.getRefreshToken();
      if (rt == null) return false;
      final res = await Dio().post(
        '${Api.baseUrl}${Api.refresh}',
        data: {'refreshToken': rt},
      );
      final data = res.data['data'];
      await StorageService.saveTokens(
        accessToken:  data['accessToken'],
        refreshToken: data['refreshToken'],
      );
      return true;
    } catch (_) {
      await StorageService.clearTokens();
      return false;
    } finally {
      _refreshing = false;
    }
  }

  static dynamic _unwrap(Response r) {
    final body = r.data;
    if (body is Map && body['data'] != null) return body['data'];
    return body;
  }

  static ApiException _wrap(DioException e) {
    final res  = e.response;
    final body = res?.data;
    return ApiException(
      statusCode: res?.statusCode ?? 0,
      code:    body?['code']    ?? 'network_error',
      message: body?['message'] ?? e.message ?? 'Unknown error',
      fields:  body?['fields'],
    );
  }

  static Future<dynamic> get(String path,
      {Map<String, dynamic>? params}) async {
    try {
      final r = await _dio.get(path, queryParameters: params);
      return _unwrap(r);
    } on DioException catch (e) { throw _wrap(e); }
  }

  static Future<dynamic> post(String path, {dynamic data}) async {
    try {
      final r = await _dio.post(path, data: data);
      return _unwrap(r);
    } on DioException catch (e) { throw _wrap(e); }
  }

  static Future<dynamic> put(String path, {dynamic data}) async {
    try {
      final r = await _dio.put(path, data: data);
      return _unwrap(r);
    } on DioException catch (e) { throw _wrap(e); }
  }

  static Future<dynamic> patch(String path, {dynamic data}) async {
    try {
      final r = await _dio.patch(path, data: data);
      return _unwrap(r);
    } on DioException catch (e) { throw _wrap(e); }
  }

  static Future<dynamic> delete(String path, {dynamic data}) async {
    try {
      final r = await _dio.delete(path, data: data);
      return _unwrap(r);
    } on DioException catch (e) { throw _wrap(e); }
  }

  static Future<dynamic> upload(String path, FormData form) async {
    try {
      final r = await _dio.post(path, data: form,
        options: Options(contentType: 'multipart/form-data'));
      return _unwrap(r);
    } on DioException catch (e) { throw _wrap(e); }
  }
}
