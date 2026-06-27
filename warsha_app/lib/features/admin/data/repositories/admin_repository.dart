import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/admin/data/datasources/admin_remote_data_source.dart';
import 'package:warsha_app/features/admin/data/models/admin_request_models.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';

class AdminRepository with BaseRepository {
  final AdminRemoteDataSource _remoteDataSource;

  AdminRepository({required AdminRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  // Users
  Future<Either<Failure, List<UserModel>>> getUsers() =>
      call(() => _remoteDataSource.getUsers());

  Future<Either<Failure, void>> disableUser(String id) =>
      call(() => _remoteDataSource.disableUser(id));

  Future<Either<Failure, void>> enableUser(String id) =>
      call(() => _remoteDataSource.enableUser(id));

  // Workshops
  Future<Either<Failure, List<WorkshopModel>>> getWorkshops() =>
      call(() => _remoteDataSource.getWorkshops());

  Future<Either<Failure, List<WorkshopModel>>> getPendingWorkshops() =>
      call(() => _remoteDataSource.getPendingWorkshops());

  Future<Either<Failure, void>> approveWorkshop(String id) =>
      call(() => _remoteDataSource.approveWorkshop(id));

  Future<Either<Failure, void>> rejectWorkshop(String id, String notes) =>
      call(() => _remoteDataSource.rejectWorkshop(id, notes));

  Future<Either<Failure, void>> suspendWorkshop(String id) =>
      call(() => _remoteDataSource.suspendWorkshop(id));

  Future<Either<Failure, void>> restoreWorkshop(String id) =>
      call(() => _remoteDataSource.restoreWorkshop(id));

  // Pending Updates
  Future<Either<Failure, List<WorkshopPendingUpdateModel>>> getPendingUpdates() =>
      call(() => _remoteDataSource.getPendingUpdates());

  Future<Either<Failure, void>> approveUpdate(String id) =>
      call(() => _remoteDataSource.approveUpdate(id));

  Future<Either<Failure, void>> rejectUpdate(String id) =>
      call(() => _remoteDataSource.rejectUpdate(id));

  // Reviews
  Future<Either<Failure, void>> deleteReview(String id) =>
      call(() => _remoteDataSource.deleteReview(id));

  // Broadcast
  Future<Either<Failure, void>> broadcastNotification(
          AdminBroadcastRequestModel request) =>
      call(() => _remoteDataSource.broadcastNotification(request));

  // Lookups
  Future<Either<Failure, LookupModel>> createBrand(
          AdminLookupRequestModel request) =>
      call(() => _remoteDataSource.createBrand(request));

  Future<Either<Failure, void>> deleteBrand(String id) =>
      call(() => _remoteDataSource.deleteBrand(id));

  Future<Either<Failure, LookupModel>> createModel(
          String brandId, AdminLookupRequestModel request) =>
      call(() => _remoteDataSource.createModel(brandId, request));

  Future<Either<Failure, void>> deleteModel(String id) =>
      call(() => _remoteDataSource.deleteModel(id));

  Future<Either<Failure, LookupModel>> createColor(
          AdminLookupRequestModel request) =>
      call(() => _remoteDataSource.createColor(request));

  Future<Either<Failure, void>> deleteColor(String id) =>
      call(() => _remoteDataSource.deleteColor(id));

  Future<Either<Failure, LookupModel>> createServiceCategory(
          AdminLookupRequestModel request) =>
      call(() => _remoteDataSource.createServiceCategory(request));

  Future<Either<Failure, void>> deleteServiceCategory(String id) =>
      call(() => _remoteDataSource.deleteServiceCategory(id));

  Future<Either<Failure, ServiceModel>> createService(
          AdminServiceRequestModel request) =>
      call(() => _remoteDataSource.createService(request));

  Future<Either<Failure, void>> deleteService(String id) =>
      call(() => _remoteDataSource.deleteService(id));
}
