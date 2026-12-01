import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class ApiClient {
  ApiClient._(this.dio);

  final Dio dio;

  static Future<ApiClient> create() async {
    final documents = await getApplicationDocumentsDirectory();
    final cookies = PersistCookieJar(
      ignoreExpires: false,
      storage: FileStorage(
        '${documents.path}${Platform.pathSeparator}http_cookies',
      ),
    );
    final host = defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
    final dio = Dio(
      BaseOptions(
        baseUrl:
            const String.fromEnvironment(
              'API_BASE_URL',
              defaultValue: '',
            ).isNotEmpty
            ? const String.fromEnvironment('API_BASE_URL')
            : 'http://$host:8080',
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 15),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    dio.interceptors.add(CookieManager(cookies));
    return ApiClient._(dio);
  }

  Future<dynamic> get(String path) async => (await dio.get<dynamic>(path)).data;
  Future<dynamic> post(String path, {Object? data}) async =>
      (await dio.post<dynamic>(path, data: data)).data;
  Future<dynamic> patch(String path, {Object? data}) async =>
      (await dio.patch<dynamic>(path, data: data)).data;
  Future<void> delete(String path) async => dio.delete<void>(path);

  String messageFor(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final message = data['message'] ?? data['detail'] ?? data['error'];
        if (message is String && message.isNotEmpty) return message;
      }
      if (error.response == null) {
        return 'Could not reach the server. Check the API address and try again.';
      }
    }
    return 'Something went wrong. Please try again.';
  }
}
