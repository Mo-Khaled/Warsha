import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:warsha_app/features/dashboard/data/models/dashboard_model.dart';

class DashboardRepository with BaseRepository {
  final DashboardRemoteDataSource _remoteDataSource;

  DashboardRepository({required DashboardRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, CustomerDashboardModel>> getCustomerDashboard() =>
      call(() => _remoteDataSource.getCustomerDashboard());

  Future<Either<Failure, WorkshopDashboardModel>> getWorkshopDashboard() =>
      call(() => _remoteDataSource.getWorkshopDashboard());
}
