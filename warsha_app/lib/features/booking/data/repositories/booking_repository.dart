import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/data/models/create_booking_request_model.dart';

class BookingRepository with BaseRepository {
  final BookingRemoteDataSource _remoteDataSource;

  BookingRepository({required BookingRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, BookingModel>> createBooking(
          CreateBookingRequestModel request) =>
      call(() => _remoteDataSource.createBooking(request));

  Future<Either<Failure, List<BookingModel>>> getMyBookings() =>
      call(() => _remoteDataSource.getMyBookings());

  Future<Either<Failure, BookingModel>> getBooking(String id) =>
      call(() => _remoteDataSource.getBooking(id));

  Future<Either<Failure, void>> cancelBooking(String id) =>
      call(() => _remoteDataSource.cancelBooking(id));

  Future<Either<Failure, List<BookingModel>>> getWorkshopRequests() =>
      call(() => _remoteDataSource.getWorkshopRequests());

  Future<Either<Failure, void>> confirmBooking(String id) =>
      call(() => _remoteDataSource.confirmBooking(id));

  Future<Either<Failure, void>> rejectBooking(String id) =>
      call(() => _remoteDataSource.rejectBooking(id));
}
