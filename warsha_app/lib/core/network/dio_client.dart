import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/network/auth_interceptor.dart';
import 'package:warsha_app/core/network/error_interceptor.dart';
import 'package:warsha_app/core/storage/secure_storage.dart';

class DioClient {
  late final Dio dio;

  DioClient({required SecureStorage secureStorage}) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(
          milliseconds: AppConstants.connectTimeout,
        ),
        receiveTimeout: const Duration(
          milliseconds: AppConstants.receiveTimeout,
        ),
        contentType: 'application/json',
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(dio: dio, secureStorage: secureStorage),
      ErrorInterceptor(),
      // Headers are never logged — they carry the Authorization bearer
      // token, which must not be printed even in debug builds (debug logs
      // routinely end up in crash reports or shared adb output).
      if (kDebugMode)
        LogInterceptor(
          requestHeader: false,
          responseHeader: false,
          requestBody: true,
          responseBody: true,
        ),
    ]);
  }
}
