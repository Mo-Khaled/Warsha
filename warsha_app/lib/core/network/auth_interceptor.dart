import 'dart:async';
import 'package:dio/dio.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/storage/secure_storage.dart';

class AuthInterceptor extends Interceptor {
  final Dio dio;
  final SecureStorage secureStorage;
  bool _isRefreshing = false;
  final _pendingRequests =
      <({Completer<Response> completer, RequestOptions options})>[];

  AuthInterceptor({required this.dio, required this.secureStorage});

  static final _publicPaths = {
    ApiConstants.login,
    ApiConstants.register,
    ApiConstants.refresh,
    ApiConstants.verifyOtp,
    ApiConstants.resendOtp,
    ApiConstants.forgotPassword,
    ApiConstants.resetPassword,
  };

  bool _isPublicPath(String path) {
    return _publicPaths.any(
      (p) => path == p || path == '${ApiConstants.baseUrl}$p',
    );
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isPublicPath(options.path)) {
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

    if (_isPublicPath(err.requestOptions.path)) {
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
      if (refreshToken == null || refreshToken.isEmpty) {
        await secureStorage.clearAllAndNotify();
        return handler.next(err);
      }

      final refreshDio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          contentType: 'application/json',
        ),
      );

      final response = await refreshDio.post(
        ApiConstants.refresh,
        data: {'refreshToken': refreshToken},
      );

      final newAccessToken = response.data['accessToken'] as String? ?? '';
      final newRefreshToken = response.data['refreshToken'] as String? ?? '';

      // Guard against a successful HTTP response that returns empty tokens.
      if (newAccessToken.isEmpty || newRefreshToken.isEmpty) {
        await secureStorage.clearAllAndNotify();
        for (final pending in _pendingRequests) {
          pending.completer.completeError(err);
        }
        return handler.next(err);
      }

      await secureStorage.saveAccessToken(newAccessToken);
      await secureStorage.saveRefreshToken(newRefreshToken);

      final retryOptions = err.requestOptions;
      retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      final retryResponse = await dio.fetch(retryOptions);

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
    } on DioException catch (refreshError) {
      if (refreshError.response?.statusCode == 401 ||
          refreshError.response?.statusCode == 403) {
        // Session is definitively invalid â€” clear credentials and notify the
        // app so the AuthBloc can redirect the user to the login screen.
        await secureStorage.clearAllAndNotify();
      }
      for (final pending in _pendingRequests) {
        pending.completer.completeError(refreshError);
      }
      handler.next(err);
    } finally {
      _isRefreshing = false;
      _pendingRequests.clear();
    }
  }
}
