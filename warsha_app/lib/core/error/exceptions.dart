class ServerException implements Exception {
  final String message;
  final int? statusCode;

  const ServerException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class UnauthorizedException implements Exception {
  final String message;
  const UnauthorizedException([this.message = 'Unauthorized']);
}

class ForbiddenException implements Exception {
  final String message;
  final String? code;
  const ForbiddenException([this.message = 'Access denied', this.code]);
}

class NotFoundException implements Exception {
  final String message;
  const NotFoundException([this.message = 'Resource not found']);
}

class ValidationException implements Exception {
  final String message;
  const ValidationException([this.message = 'Invalid input']);
}

class ConflictException implements Exception {
  final String message;
  final String? code;
  const ConflictException([this.message = 'Resource conflict', this.code]);
}

class RateLimitException implements Exception {
  final String message;
  const RateLimitException([this.message = 'Too many requests']);
}

class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'Cache error']);
}

class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'No internet connection']);
}
