import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warsha_app/core/error/exceptions.dart';
import 'package:warsha_app/core/network/error_interceptor.dart';

void main() {
  late ErrorInterceptor interceptor;

  setUp(() {
    interceptor = ErrorInterceptor();
  });

  DioException buildDioError({
    int? statusCode,
    Map<String, dynamic>? data,
    DioExceptionType type = DioExceptionType.badResponse,
  }) {
    return DioException(
      requestOptions: RequestOptions(path: '/test'),
      type: type,
      response: statusCode != null
          ? Response(
              requestOptions: RequestOptions(path: '/test'),
              statusCode: statusCode,
              data: data,
            )
          : null,
    );
  }

  group('ErrorInterceptor - timeout handling', () {
    test('throws NetworkException on connection timeout', () {
      final err = buildDioError(type: DioExceptionType.connectionTimeout);
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<NetworkException>()),
      );
    });

    test('throws NetworkException on receive timeout', () {
      final err = buildDioError(type: DioExceptionType.receiveTimeout);
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<NetworkException>()),
      );
    });

    test('throws NetworkException on send timeout', () {
      final err = buildDioError(type: DioExceptionType.sendTimeout);
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<NetworkException>()),
      );
    });

    test('throws NetworkException on connection error', () {
      final err = buildDioError(type: DioExceptionType.connectionError);
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('ErrorInterceptor - HTTP status code mapping', () {
    test('400 throws ValidationException', () {
      final err = buildDioError(
        statusCode: 400,
        data: {'error': 'Email is required'},
      );
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<ValidationException>().having(
          (e) => e.message, 'message', 'Email is required',
        )),
      );
    });

    test('401 throws UnauthorizedException', () {
      final err = buildDioError(
        statusCode: 401,
        data: {'error': 'Invalid credentials'},
      );
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<UnauthorizedException>().having(
          (e) => e.message, 'message', 'Invalid credentials',
        )),
      );
    });

    test('403 throws ForbiddenException', () {
      final err = buildDioError(
        statusCode: 403,
        data: {'error': 'Admin only'},
      );
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<ForbiddenException>().having(
          (e) => e.message, 'message', 'Admin only',
        )),
      );
    });

    test('404 throws NotFoundException', () {
      final err = buildDioError(
        statusCode: 404,
        data: {'error': 'Workshop not found'},
      );
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<NotFoundException>().having(
          (e) => e.message, 'message', 'Workshop not found',
        )),
      );
    });

    test('409 throws ConflictException', () {
      final err = buildDioError(
        statusCode: 409,
        data: {'error': 'Email already taken'},
      );
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<ConflictException>().having(
          (e) => e.message, 'message', 'Email already taken',
        )),
      );
    });

    test('422 throws ValidationException', () {
      final err = buildDioError(
        statusCode: 422,
        data: {'error': 'Invalid date format'},
      );
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<ValidationException>().having(
          (e) => e.message, 'message', 'Invalid date format',
        )),
      );
    });

    test('429 throws RateLimitException', () {
      final err = buildDioError(
        statusCode: 429,
        data: {'error': 'Rate limit exceeded'},
      );
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<RateLimitException>().having(
          (e) => e.message, 'message', 'Rate limit exceeded',
        )),
      );
    });

    test('500 throws ServerException', () {
      final err = buildDioError(
        statusCode: 500,
        data: {'error': 'Internal server error'},
      );
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<ServerException>().having(
          (e) => e.statusCode, 'statusCode', 500,
        )),
      );
    });

    test('unknown status code throws ServerException with statusCode', () {
      final err = buildDioError(statusCode: 503);
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<ServerException>().having(
          (e) => e.statusCode, 'statusCode', 503,
        )),
      );
    });
  });

  group('ErrorInterceptor - message extraction', () {
    test('extracts error message from response data', () {
      final err = buildDioError(
        statusCode: 400,
        data: {'error': 'Custom error message'},
      );
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<ValidationException>().having(
          (e) => e.message, 'message', 'Custom error message',
        )),
      );
    });

    test('uses default message when data has no error key', () {
      final err = buildDioError(
        statusCode: 400,
        data: {'message': 'not the right key'},
      );
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<ValidationException>().having(
          (e) => e.message, 'message', 'An unexpected error occurred',
        )),
      );
    });

    test('uses default message when data is not a map', () {
      final err = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 400,
          data: 'plain string',
        ),
      );
      expect(
        () => interceptor.onError(err, _NoOpErrorHandler()),
        throwsA(isA<ValidationException>().having(
          (e) => e.message, 'message', 'An unexpected error occurred',
        )),
      );
    });
  });
}

class _NoOpErrorHandler extends ErrorInterceptorHandler {}
