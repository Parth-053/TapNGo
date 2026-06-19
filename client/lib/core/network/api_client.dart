import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';  
import '../constants/app_strings.dart';
import '../storage/local_storage.dart';
import 'interceptors/auth_interceptor.dart';

class ApiClient {
  static ApiClient? _instance;
  late final Dio _dio;

  ApiClient._internal(LocalStorage storage) {
    _dio = Dio(BaseOptions(
      baseUrl:         AppStrings.apiBaseUrl,
      connectTimeout:  const Duration(seconds: 30),
      receiveTimeout:  const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept':       'application/json',
      },
    ));

    _dio.interceptors.addAll([
      AuthInterceptor(storage),
      LogInterceptor(
        requestBody:  true,
        responseBody: true, 
        logPrint:     (obj) => debugPrint('[TapNGo API] $obj'),
      ),
    ]);
  }

  factory ApiClient(LocalStorage storage) {
    _instance ??= ApiClient._internal(storage);
    return _instance!;
  }

  // ── GET ───────────────────────────────────────────────────────────────
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final res = await _dio.get(path, queryParameters: queryParams);
      return res.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ── POST ──────────────────────────────────────────────────────────────
  Future<dynamic> post(String path, {dynamic data}) async {
    try {
      final res = await _dio.post(path, data: data);
      return res.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ── PUT ───────────────────────────────────────────────────────────────
  Future<dynamic> put(String path, {dynamic data}) async {
    try {
      final res = await _dio.put(path, data: data);
      return res.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ── Error Handler ─────────────────────────────────────────────────────
  Exception _handleError(DioException e) {
    final msg = e.response?.data?['message'] ?? e.message ?? 'Unknown error';
    return Exception(msg);
  }
}