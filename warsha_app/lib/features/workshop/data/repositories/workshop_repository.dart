import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/workshop/data/datasources/workshop_remote_data_source.dart';
import 'package:warsha_app/features/workshop/data/models/create_workshop_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/set_working_hours_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/update_workshop_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/working_hours_model.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_branch_model.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';

class WorkshopRepository with BaseRepository {
  final WorkshopRemoteDataSource _remoteDataSource;

  WorkshopRepository({required WorkshopRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, WorkshopModel>> createWorkshop(
          CreateWorkshopRequestModel request) =>
      call(() => _remoteDataSource.createWorkshop(request));

  Future<Either<Failure, WorkshopModel>> getWorkshop(String id) =>
      call(() => _remoteDataSource.getWorkshop(id));

  Future<Either<Failure, WorkshopModel>> getMyWorkshop() =>
      call(() => _remoteDataSource.getMyWorkshop());

  Future<Either<Failure, void>> updateWorkshop(
          String id, UpdateWorkshopRequestModel request) =>
      call(() => _remoteDataSource.updateWorkshop(id, request));

  Future<Either<Failure, List<WorkshopModel>>> searchWorkshops(
          {String? query}) =>
      call(() => _remoteDataSource.searchWorkshops(query: query));

  Future<Either<Failure, List<WorkshopModel>>> getNearbyWorkshops(
          double lat, double lng, {double? radius}) =>
      call(() => _remoteDataSource.getNearbyWorkshops(lat, lng, radius: radius));

  Future<Either<Failure, void>> toggleOpen(String id) =>
      call(() => _remoteDataSource.toggleOpen(id));

  Future<Either<Failure, WorkshopModel>> resubmit(String id) =>
      call(() => _remoteDataSource.resubmit(id));

  Future<Either<Failure, void>> setWorkingHours(
          String id, SetWorkingHoursRequestModel request) =>
      call(() => _remoteDataSource.setWorkingHours(id, request));

  Future<Either<Failure, List<WorkingHoursModel>>> getWorkingHours(String id) =>
      call(() => _remoteDataSource.getWorkingHours(id));

  Future<Either<Failure, List<String>>> getFavoriteWorkshopIds() =>
      call(() => _remoteDataSource.getFavoriteWorkshopIds());

  Future<Either<Failure, void>> addFavorite(String workshopId) =>
      call(() => _remoteDataSource.addFavorite(workshopId));

  Future<Either<Failure, void>> removeFavorite(String workshopId) =>
      call(() => _remoteDataSource.removeFavorite(workshopId));

  Future<Either<Failure, WorkshopModel>> uploadPhoto(
          String id, File imageFile) =>
      call(() => _remoteDataSource.uploadPhoto(id, imageFile));

  Future<Either<Failure, WorkshopModel>> deletePhoto(
          String id, String photoId) =>
      call(() => _remoteDataSource.deletePhoto(id, photoId));

  Future<Either<Failure, WorkshopModel>> createBranch(
          String id, CreateWorkshopBranchRequestModel request) =>
      call(() => _remoteDataSource.createBranch(id, request));

  Future<Either<Failure, WorkshopModel>> updateBranch(
          String id, String branchId, UpdateWorkshopBranchRequestModel request) =>
      call(() => _remoteDataSource.updateBranch(id, branchId, request));

  Future<Either<Failure, WorkshopModel>> deleteBranch(
          String id, String branchId) =>
      call(() => _remoteDataSource.deleteBranch(id, branchId));
}
