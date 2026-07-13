import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/export/data/datasources/export_remote_data_source.dart';

class ExportRepository with BaseRepository {
  final ExportRemoteDataSource _remoteDataSource;

  ExportRepository({required ExportRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, Uint8List>> exportVehicleHistory(String vehicleId) =>
      call(() => _remoteDataSource.exportVehicleHistory(vehicleId));

  Future<Either<Failure, Uint8List>> exportBookings() =>
      call(() => _remoteDataSource.exportBookings());

  Future<Either<Failure, Uint8List>> exportJobs() =>
      call(() => _remoteDataSource.exportJobs());

  Future<Either<Failure, Uint8List>> exportReviews() =>
      call(() => _remoteDataSource.exportReviews());
}
