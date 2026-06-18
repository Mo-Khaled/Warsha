import 'dart:async';
import 'package:dio/dio.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/storage/secure_storage.dart';

class AuthInterceptor extends Interceptor {
  final Dio dio;
  final SecureStorage secureStorage;
  bool _isRefreshing = false;
  final _pendingRequests = <({Completer<Response> completer, RequestOptions options})>[];

  AuthInterceptor({required this.dio, required this.secureStorage});

  static final _publicPaths = {
    ApiConstants.login,
    ApiConstants.register,
    ApiConstants.refresh,
  };

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final path = options.path;
    if (_publicPaths.any((p) => path.endsWith(p))) {
      return handler.next(options);
    }

    final token = await secureStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    final path = err.requestOptions.path;
    if (_publicPaths.any((p) => path.endsWith(p)) ||
        path.endsWith(ApiConstants.refresh)) {
      return handler.next(err);
    }

    if (_isRefreshing) {
      final completer = Completer<Response>();
      _pendingRequests.add((completer: completer, options: err.requestOptions));
      try {
        final response = await completer.future;
        return handler.resolve(response);
      } catch (e) {
        return handler.next(err);
      }
    }

    _isRefreshing = true;

    try {
      final refreshToken = await secureStorage.getRefreshToken();
      if (refreshToken == null) {
        await secureStorage.clearAll();
        return handler.next(err);
      }

      final refreshDio = Dio(BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        contentType: 'application/json',
      ));

      final response = await refreshDio.post(
        ApiConstants.refresh,
        data: {'refreshToken': refreshToken},
      );

      final newAccessToken = response.data['accessToken'] as String;
      final newRefreshToken = response.data['refreshToken'] as String;

      await secureStorage.saveAccessToken(newAccessToken);
      await secureStorage.saveRefreshToken(newRefreshToken);

      // Retry original request
      final retryOptions = err.requestOptions;
      retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      final retryResponse = await dio.fetch(retryOptions);

      // Resolve pending requests
      for (final pending in _pendingRequests) {
        pending.options.headers['Authorization'] = 'Bearer $newAccessToken';
        try {
          final r = await dio.fetch(pending.options);
          pending.completer.complete(r);
        } catch (e) {
          pending.completer.completeError(e);
        }
      }

      handler.resolve(retryResponse);
    } catch (_) {
      await secureStorage.clearAll();
      for (final pending in _pendingRequests) {
        pending.completer.completeError(err);
      }
      handler.next(err);
    } finally {
      _isRefreshing = false;
      _pendingRequests.clear();
    }
  }
}
