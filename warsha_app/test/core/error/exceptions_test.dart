import 'package:flutter_test/flutter_test.dart';
import 'package:warsha_app/core/error/exceptions.dart';

void main() {
  group('ServerException', () {
    test('stores message and statusCode', () {
      const ex = ServerException('server down', statusCode: 500);
      expect(ex.message, 'server down');
      expect(ex.statusCode, 500);
      expect(ex.toString(), 'server down');
    });

    test('statusCode defaults to null', () {
      const ex = ServerException('fail');
      expect(ex.statusCode, isNull);
    });
  });

  group('UnauthorizedException', () {
    test('default message', () {
      const ex = UnauthorizedException();
      expect(ex.message, 'Unauthorized');
    });

    test('custom message', () {
      const ex = UnauthorizedException('Token expired');
      expect(ex.message, 'Token expired');
    });
  });

  group('ForbiddenException', () {
    test('default message', () {
      const ex = ForbiddenException();
      expect(ex.message, 'Access denied');
    });

    test('custom message', () {
      const ex = ForbiddenException('Admin only');
      expect(ex.message, 'Admin only');
    });
  });

  group('NotFoundException', () {
    test('default message', () {
      const ex = NotFoundException();
      expect(ex.message, 'Resource not found');
    });

    test('custom message', () {
      const ex = NotFoundException('User not found');
      expect(ex.message, 'User not found');
    });
  });

  group('ValidationException', () {
    test('default message', () {
      const ex = ValidationException();
      expect(ex.message, 'Invalid input');
    });

    test('custom message', () {
      const ex = ValidationException('Email required');
      expect(ex.message, 'Email required');
    });
  });

  group('ConflictException', () {
    test('default message', () {
      const ex = ConflictException();
      expect(ex.message, 'Resource conflict');
    });

    test('custom message', () {
      const ex = ConflictException('Already exists');
      expect(ex.message, 'Already exists');
    });
  });

  group('RateLimitException', () {
    test('default message', () {
      const ex = RateLimitException();
      expect(ex.message, 'Too many requests');
    });

    test('custom message', () {
      const ex = RateLimitException('Slow down');
      expect(ex.message, 'Slow down');
    });
  });

  group('CacheException', () {
    test('default message', () {
      const ex = CacheException();
      expect(ex.message, 'Cache error');
    });
  });

  group('NetworkException', () {
    test('default message', () {
      const ex = NetworkException();
      expect(ex.message, 'No internet connection');
    });

    test('custom message', () {
      const ex = NetworkException('Connection timed out');
      expect(ex.message, 'Connection timed out');
    });
  });
}
