import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/exceptions.dart';
import 'package:warsha_app/core/error/failures.dart';

mixin BaseRepository {
  Future<Either<Failure, T>> call<T>(Future<T> Function() fn) async {
    try {
      return Right(await fn());
    } on UnauthorizedException {
      return const Left(UnauthorizedFailure());
    } on ForbiddenException catch (e) {
      return Left(ForbiddenFailure(e.message));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on ConflictException catch (e) {
      return Left(ConflictFailure(e.message));
    } on RateLimitException catch (e) {
      return Left(RateLimitFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
