import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/vehicle/data/datasources/vehicle_remote_data_source.dart';
import 'package:warsha_app/features/vehicle/data/models/create_vehicle_request_model.dart';
import 'package:warsha_app/features/vehicle/data/models/update_vehicle_request_model.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';

class VehicleRepository with BaseRepository {
  final VehicleRemoteDataSource _remoteDataSource;

  VehicleRepository({required VehicleRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, List<VehicleModel>>> getVehicles() =>
      call(() => _remoteDataSource.getVehicles());

  Future<Either<Failure, VehicleModel>> getVehicle(String id) =>
      call(() => _remoteDataSource.getVehicle(id));

  Future<Either<Failure, VehicleModel>> createVehicle(
    CreateVehicleRequestModel request,
  ) => call(() => _remoteDataSource.createVehicle(request));

  Future<Either<Failure, VehicleModel>> updateVehicle(
    String id,
    UpdateVehicleRequestModel request,
  ) => call(() => _remoteDataSource.updateVehicle(id, request));

  Future<Either<Failure, void>> updateMileage(String id, int mileage) =>
      call(() => _remoteDataSource.updateMileage(id, mileage));

  Future<Either<Failure, VehicleModel>> uploadPhoto(
    String id,
    File imageFile,
  ) => call(() => _remoteDataSource.uploadPhoto(id, imageFile));

  Future<Either<Failure, VehicleModel>> deletePhoto(String id) =>
      call(() => _remoteDataSource.deletePhoto(id));

  Future<Either<Failure, void>> deleteVehicle(String id) =>
      call(() => _remoteDataSource.deleteVehicle(id));
}
