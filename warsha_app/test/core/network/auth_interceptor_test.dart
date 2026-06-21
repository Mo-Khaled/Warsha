import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/auth_interceptor.dart';
import 'package:warsha_app/core/storage/secure_storage.dart';

class MockSecureStorage extends Mock implements SecureStorage {}

void main() {
  late AuthInterceptor interceptor;
  late MockSecureStorage mockStorage;
  late Dio dio;

  setUp(() {
    mockStorage = MockSecureStorage();
    dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
    interceptor = AuthInterceptor(dio: dio, secureStorage: mockStorage);
  });

  group('AuthInterceptor - public path detection', () {
    test('login is a public path and skips auth header', () async {
      final options = RequestOptions(path: ApiConstants.login);
      final handler = MockRequestHandler();

      interceptor.onRequest(options, handler);

      await Future.delayed(Duration.zero);
      verify(() => handler.next(options)).called(1);
      expect(options.headers.containsKey('Authorization'), isFalse);
    });

    test('register is a public path', () async {
      final options = RequestOptions(path: ApiConstants.register);
      final handler = MockRequestHandler();

      interceptor.onRequest(options, handler);

      await Future.delayed(Duration.zero);
      verify(() => handler.next(options)).called(1);
      expect(options.headers.containsKey('Authorization'), isFalse);
    });

    test('refresh is a public path', () async {
      final options = RequestOptions(path: ApiConstants.refresh);
      final handler = MockRequestHandler();

      interceptor.onRequest(options, handler);

      await Future.delayed(Duration.zero);
      verify(() => handler.next(options)).called(1);
      expect(options.headers.containsKey('Authorization'), isFalse);
    });

    test('verifyOtp is a public path', () async {
      final options = RequestOptions(path: ApiConstants.verifyOtp);
      final handler = MockRequestHandler();

      interceptor.onRequest(options, handler);

      await Future.delayed(Duration.zero);
      verify(() => handler.next(options)).called(1);
      expect(options.headers.containsKey('Authorization'), isFalse);
    });

    test('resendOtp is a public path', () async {
      final options = RequestOptions(path: ApiConstants.resendOtp);
      final handler = MockRequestHandler();

      interceptor.onRequest(options, handler);

      await Future.delayed(Duration.zero);
      verify(() => handler.next(options)).called(1);
      expect(options.headers.containsKey('Authorization'), isFalse);
    });
  });

  group('AuthInterceptor - token attachment', () {
    test('attaches Bearer token to non-public paths', () async {
      when(() => mockStorage.getAccessToken())
          .thenAnswer((_) async => 'test-token-123');

      final options = RequestOptions(path: ApiConstants.userMe);
      final handler = MockRequestHandler();

      interceptor.onRequest(options, handler);

      await Future.delayed(const Duration(milliseconds: 50));
      expect(options.headers['Authorization'], 'Bearer test-token-123');
    });

    test('does not attach header when no token stored', () async {
      when(() => mockStorage.getAccessToken())
          .thenAnswer((_) async => null);

      final options = RequestOptions(path: ApiConstants.userMe);
      final handler = MockRequestHandler();

      interceptor.onRequest(options, handler);

      await Future.delayed(const Duration(milliseconds: 50));
      expect(options.headers.containsKey('Authorization'), isFalse);
    });
  });

  group('AuthInterceptor - 401 handling', () {
    test('does not attempt refresh on public path 401', () async {
      final err = DioException(
        requestOptions: RequestOptions(path: ApiConstants.login),
        response: Response(
          requestOptions: RequestOptions(path: ApiConstants.login),
          statusCode: 401,
        ),
      );
      final handler = MockErrorHandler();

      interceptor.onError(err, handler);

      await Future.delayed(const Duration(milliseconds: 50));
      verify(() => handler.next(err)).called(1);
      verifyNever(() => mockStorage.getRefreshToken());
    });

    test('does not attempt refresh on refresh endpoint 401', () async {
      final err = DioException(
        requestOptions: RequestOptions(path: ApiConstants.refresh),
        response: Response(
          requestOptions: RequestOptions(path: ApiConstants.refresh),
          statusCode: 401,
        ),
      );
      final handler = MockErrorHandler();

      interceptor.onError(err, handler);

      await Future.delayed(const Duration(milliseconds: 50));
      verify(() => handler.next(err)).called(1);
      verifyNever(() => mockStorage.getRefreshToken());
    });

    test('clears storage when no refresh token available', () async {
      when(() => mockStorage.getRefreshToken())
          .thenAnswer((_) async => null);
      when(() => mockStorage.clearAll())
          .thenAnswer((_) async {});

      final err = DioException(
        requestOptions: RequestOptions(path: ApiConstants.userMe),
        response: Response(
          requestOptions: RequestOptions(path: ApiConstants.userMe),
          statusCode: 401,
        ),
      );
      final handler = MockErrorHandler();

      interceptor.onError(err, handler);

      await Future.delayed(const Duration(milliseconds: 50));
      verify(() => mockStorage.clearAll()).called(1);
    });

    test('passes through non-401 errors without refresh attempt', () async {
      final err = DioException(
        requestOptions: RequestOptions(path: ApiConstants.userMe),
        response: Response(
          requestOptions: RequestOptions(path: ApiConstants.userMe),
          statusCode: 500,
        ),
      );
      final handler = MockErrorHandler();

      interceptor.onError(err, handler);

      await Future.delayed(const Duration(milliseconds: 50));
      verify(() => handler.next(err)).called(1);
      verifyNever(() => mockStorage.getRefreshToken());
    });
  });
}

class MockRequestHandler extends Mock implements RequestInterceptorHandler {}

class MockErrorHandler extends Mock implements ErrorInterceptorHandler {}
