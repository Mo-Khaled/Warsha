import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:warsha_app/core/error/exceptions.dart';
import 'package:warsha_app/core/error/failures.dart';

mixin BaseRepository {
  Future<Either<Failure, T>> call<T>(Future<T> Function() fn) async {
    try {
      return Right(await fn());
    } on UnauthorizedException {
      return const Left(UnauthorizedFailure());
    } on ForbiddenException catch (e) {
      return Left(ForbiddenFailure(e.message, e.code));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on ConflictException catch (e) {
      return Left(ConflictFailure(e.message, e.code));
    } on RateLimitException catch (e) {
      return Left(RateLimitFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ServerFailure(e.message));
    } on DioException catch (e) {
      // When the ErrorInterceptor throws inside onError(), Dio re-wraps the
      // exception as DioException(type: unknown, error: <our exception>).
      // Unwrap it here so the typed failure mapping still works.
      final inner = e.error;
      if (inner is UnauthorizedException) {
        return const Left(UnauthorizedFailure());
      }
      if (inner is ForbiddenException) {
        return Left(ForbiddenFailure(inner.message, inner.code));
      }
      if (inner is NotFoundException) {
        return Left(NotFoundFailure(inner.message));
      }
      if (inner is ConflictException) {
        return Left(ConflictFailure(inner.message, inner.code));
      }
      if (inner is RateLimitException) {
        return Left(RateLimitFailure(inner.message));
      }
      if (inner is NetworkException) return Left(NetworkFailure(inner.message));
      if (inner is ServerException) return Left(ServerFailure(inner.message));
      if (inner is ValidationException) {
        return Left(ServerFailure(inner.message));
      }
      return Left(NetworkFailure(e.message ?? 'An unexpected error occurred'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
