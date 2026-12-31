import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../storage/local_storage.dart';
import 'api_exception.dart';

/// Standard API response envelope matching Swagger `ResponseEntity`.
class ApiResponse<T> {
  const ApiResponse({
    required this.code,
    required this.message,
    this.data,
    this.extra,
  });

  final int code;
  final String message;
  final T? data;
  final Object? extra;
}

/// Centralized Dio HTTP client for `api.devio.org/uapi`.
///
/// Automatically injects:
/// - `course-flag` header required by all FlutterBili/Account endpoints
/// - `auth-token` header when configured via [AppConfig.authToken]
/// - `boarding-pass` header when user is logged in
class ApiClient {
  ApiClient({
    required LocalStorage storage,
    Dio? dio,
  })  : _storage = storage,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.baseUrl,
                connectTimeout: AppConfig.connectTimeout,
                receiveTimeout: AppConfig.receiveTimeout,
                responseType: ResponseType.json,
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['course-flag'] = AppConfig.courseFlag;
          if (AppConfig.authToken.isNotEmpty) {
            options.headers['auth-token'] = AppConfig.authToken;
          }
          final token = _storage.boardingPass;
          if (token != null && token.isNotEmpty) {
            options.headers['boarding-pass'] = token;
          }
          if (kDebugMode) {
            developer.log(
              '--> ${options.method} ${options.uri}',
              name: 'ApiClient',
            );
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            developer.log(
              '<-- ${response.statusCode} ${response.requestOptions.uri}',
              name: 'ApiClient',
            );
          }
          handler.next(response);
        },
        onError: (error, handler) {
          if (kDebugMode) {
            developer.log(
              '<-- ERR ${error.response?.statusCode} ${error.requestOptions.uri}: ${error.message}',
              name: 'ApiClient',
            );
          }
          handler.next(error);
        },
      ),
    );
  }

  final LocalStorage _storage;
  final Dio _dio;

  /// Sends an authenticated or public HTTP `GET` request.
  Future<ApiResponse<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool needLogin = false,
  }) =>
      _request(
        method: 'GET',
        path: path,
        queryParameters: queryParameters,
        needLogin: needLogin,
      );

  /// Sends an authenticated or public HTTP `POST` request.
  Future<ApiResponse<dynamic>> post(
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? data,
    bool needLogin = false,
  }) =>
      _request(
        method: 'POST',
        path: path,
        queryParameters: queryParameters,
        data: data,
        needLogin: needLogin,
      );

  /// Sends an authenticated or public HTTP `DELETE` request.
  Future<ApiResponse<dynamic>> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool needLogin = false,
  }) =>
      _request(
        method: 'DELETE',
        path: path,
        queryParameters: queryParameters,
        needLogin: needLogin,
      );

  /// Executes the HTTP call after enforcing the client-side login guard.
  Future<ApiResponse<dynamic>> _request({
    required String method,
    required String path,
    Map<String, dynamic>? queryParameters,
    Object? data,
    required bool needLogin,
  }) async {
    if (needLogin &&
        (_storage.boardingPass == null || _storage.boardingPass!.isEmpty)) {
      throw const NeedLoginException();
    }

    try {
      final response = await _dio.request<dynamic>(
        path,
        queryParameters: queryParameters,
        data: data,
        options: Options(method: method),
      );
      return _parseEnvelope(response);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  /// Validates HTTP status and unwraps the backend `ResponseEntity` envelope.
  ///
  /// Throws [NeedLoginException] on `401`, [NeedAuthException] on `403`,
  /// and [ServerException] on any non-zero business `code`.
  ApiResponse<dynamic> _parseEnvelope(Response<dynamic> response) {
    final statusCode = response.statusCode ?? 0;
    if (statusCode == 401) {
      throw const NeedLoginException();
    }
    if (statusCode == 403) {
      throw const NeedAuthException();
    }

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw ServerException('接口返回格式异常', code: statusCode);
    }

    final code = _toInt(body['code']);
    final msg = body['msg']?.toString() ?? '';

    if (code == 401) {
      throw NeedLoginException(msg.isEmpty ? '请先登录后再继续操作' : msg);
    }
    if (code == 403) {
      throw NeedAuthException(msg.isEmpty ? '接口鉴权失败' : msg);
    }
    if (code != 0) {
      throw ServerException(msg.isEmpty ? '请求失败 ($code)' : msg, code: code);
    }

    return ApiResponse<dynamic>(
      code: code,
      message: msg,
      data: body['data'],
      extra: body['extra'],
    );
  }

  /// Translates low-level [DioException] failures into domain [ApiException]s.
  ApiException _mapDioError(DioException error) {
    final status = error.response?.statusCode;
    if (status == 401) return const NeedLoginException();
    if (status == 403) return const NeedAuthException();
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const NetworkException('请求超时，请检查网络连接');
    }
    if (error.type == DioExceptionType.connectionError) {
      return const NetworkException('无法连接服务器，请检查网络设置');
    }
    final data = error.response?.data;
    if (data is Map<String, dynamic> && data['msg'] != null) {
      return ServerException(data['msg'].toString(), code: status);
    }
    return NetworkException(error.message ?? '网络请求失败', status);
  }

  int _toInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return int.tryParse(raw?.toString() ?? '') ?? -1;
  }
}
