import 'package:dio/dio.dart';
import 'package:warsha_app/core/error/exceptions.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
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
    if (data is Map<String, dynamic> && data.containsKey('error')) {
      message = data['error'] as String;
    }

    switch (statusCode) {
      case 400:
        throw ValidationException(message);
      case 401:
        throw UnauthorizedException(message);
      case 403:
        throw ForbiddenException(message);
      case 404:
        throw NotFoundException(message);
      case 409:
        throw ConflictException(message);
      case 422:
        throw ValidationException(message);
      case 429:
        throw RateLimitException(message);
      default:
        throw ServerException(message, statusCode: statusCode);
    }
  }
}
