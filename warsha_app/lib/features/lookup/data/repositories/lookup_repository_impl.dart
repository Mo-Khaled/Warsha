import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/lookup/data/datasources/lookup_remote_data_source.dart';

class LookupRepository with BaseRepository {
  final LookupRemoteDataSource _remoteDataSource;

  LookupRepository({required LookupRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, List<LookupModel>>> getBrands() =>
      call(() => _remoteDataSource.getBrands());

  Future<Either<Failure, List<VehicleModelLookup>>> getModels(String brandId) =>
      call(() => _remoteDataSource.getModels(brandId));

  Future<Either<Failure, List<LookupModel>>> getFuelTypes() =>
      call(() => _remoteDataSource.getFuelTypes());

  Future<Either<Failure, List<LookupModel>>> getTransmissionTypes() =>
      call(() => _remoteDataSource.getTransmissionTypes());

  Future<Either<Failure, List<LookupModel>>> getColors() =>
      call(() => _remoteDataSource.getColors());

  Future<Either<Failure, List<LookupModel>>> getServiceCategories() =>
      call(() => _remoteDataSource.getServiceCategories());

  Future<Either<Failure, List<ServiceModel>>> getServices() =>
      call(() => _remoteDataSource.getServices());

  Future<Either<Failure, List<LookupModel>>> getReminderTypes() =>
      call(() => _remoteDataSource.getReminderTypes());
}
