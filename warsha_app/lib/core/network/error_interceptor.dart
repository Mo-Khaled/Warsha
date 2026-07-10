import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:warsha_app/core/error/exceptions.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        'API Error [${err.response?.statusCode}] ${err.requestOptions.path}: ${err.response?.data}',
      );
    }

    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout) {
      throw const NetworkException('Connection timed out');
    }

    if (err.type == DioExceptionType.connectionError) {
      throw const NetworkException();
    }

    final statusCode = err.response?.statusCode;
    final data = err.response?.data;

    String message = 'An unexpected error occurred';
    String? code;
    if (data is Map<String, dynamic>) {
      if (data.containsKey('code')) {
        code = data['code']?.toString();
      }
      if (data.containsKey('error')) {
        message = data['error'].toString();
      } else if (data.containsKey('message')) {
        message = data['message'].toString();
      } else if (data.containsKey('errors')) {
        // .NET validation problem details: prefer field errors over generic title
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          message = errors.values.expand((v) => v is List ? v : [v]).join(', ');
        } else if (data.containsKey('title')) {
          message = data['title'].toString();
        }
      } else if (data.containsKey('title')) {
        message = data['title'].toString();
      }
    } else if (data is String && data.isNotEmpty) {
      message = data;
    }

    switch (statusCode) {
      case 400:
        throw ValidationException(message);
      case 401:
        throw UnauthorizedException(message);
      case 403:
        throw ForbiddenException(message, code);
      case 404:
        throw NotFoundException(message);
      case 409:
        throw ConflictException(message, code);
      case 422:
        throw ValidationException(message);
      case 429:
        throw RateLimitException(message);
      default:
        throw ServerException(message, statusCode: statusCode);
    }
  }
}
