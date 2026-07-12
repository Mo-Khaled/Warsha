import 'dart:io';

import 'package:dio/dio.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/workshop/data/models/create_workshop_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/set_working_hours_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/update_workshop_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/working_hours_model.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_branch_model.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';

abstract class WorkshopRemoteDataSource {
  Future<WorkshopModel> createWorkshop(CreateWorkshopRequestModel request);
  Future<WorkshopModel> getWorkshop(String id);
  Future<WorkshopModel> getMyWorkshop();
  Future<void> updateWorkshop(String id, UpdateWorkshopRequestModel request);
  Future<List<WorkshopModel>> searchWorkshops({String? query});
  Future<List<WorkshopModel>> getNearbyWorkshops(double lat, double lng, {double? radius});
  Future<void> toggleOpen(String id);
  Future<WorkshopModel> resubmit(String id);
  Future<void> setWorkingHours(String id, SetWorkingHoursRequestModel request);
  Future<List<WorkingHoursModel>> getWorkingHours(String id);
  Future<List<String>> getFavoriteWorkshopIds();
  Future<void> addFavorite(String workshopId);
  Future<void> removeFavorite(String workshopId);
  Future<WorkshopModel> uploadPhoto(String id, File imageFile);
  Future<WorkshopModel> deletePhoto(String id, String photoId);
  Future<WorkshopModel> createBranch(
      String id, CreateWorkshopBranchRequestModel request);
  Future<WorkshopModel> updateBranch(
      String id, String branchId, UpdateWorkshopBranchRequestModel request);
  Future<WorkshopModel> deleteBranch(String id, String branchId);
}

class WorkshopRemoteDataSourceImpl implements WorkshopRemoteDataSource {
  final DioClient _dioClient;

  WorkshopRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<WorkshopModel> createWorkshop(CreateWorkshopRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.workshops,
      data: request.toJson(),
    );
    return WorkshopModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<WorkshopModel> getWorkshop(String id) async {
    final response = await _dioClient.dio.get(ApiConstants.workshop(id));
    return WorkshopModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<WorkshopModel> getMyWorkshop() async {
    final response = await _dioClient.dio.get(ApiConstants.myWorkshop);
    return WorkshopModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> updateWorkshop(
    String id,
    UpdateWorkshopRequestModel request,
  ) async {
    await _dioClient.dio.put(
      ApiConstants.workshop(id),
      data: request.toJson(),
    );
  }

  @override
  Future<List<WorkshopModel>> searchWorkshops({String? query}) async {
    final response = await _dioClient.dio.get(
      ApiConstants.workshopSearch,
      queryParameters: {
        'query': ?query,
      },
    );
    return (response.data as List)
        .map((e) => WorkshopModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<WorkshopModel>> getNearbyWorkshops(
    double lat,
    double lng, {
    double? radius,
  }) async {
    final response = await _dioClient.dio.get(
      ApiConstants.workshopNearby,
      queryParameters: {
        'latitude': lat,
        'longitude': lng,
        'radiusKm': ?radius,
      },
    );
    return (response.data as List)
        .map((e) => WorkshopModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> toggleOpen(String id) async {
    await _dioClient.dio.post(ApiConstants.workshopToggleOpen(id));
  }

  @override
  Future<WorkshopModel> resubmit(String id) async {
    final response = await _dioClient.dio.post(ApiConstants.workshopResubmit(id));
    return WorkshopModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> setWorkingHours(String id, SetWorkingHoursRequestModel request) async {
    await _dioClient.dio.put(
      ApiConstants.workshopWorkingHours(id),
      data: request.workingHours.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<List<WorkingHoursModel>> getWorkingHours(String id) async {
    final response = await _dioClient.dio.get(ApiConstants.workshopWorkingHours(id));
    return (response.data as List)
        .map((e) => WorkingHoursModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<String>> getFavoriteWorkshopIds() async {
    final response = await _dioClient.dio.get(ApiConstants.favoriteWorkshops);
    return (response.data as List)
        .map((e) => (e as Map<String, dynamic>)['workshopId'] as String)
        .toList();
  }

  @override
  Future<void> addFavorite(String workshopId) async {
    await _dioClient.dio.post(ApiConstants.favoriteWorkshop(workshopId));
  }

  @override
  Future<void> removeFavorite(String workshopId) async {
    await _dioClient.dio.delete(ApiConstants.favoriteWorkshop(workshopId));
  }

  @override
  Future<WorkshopModel> uploadPhoto(String id, File imageFile) async {
    final fileName = imageFile.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        imageFile.path,
        filename: fileName,
        contentType: MultipartFile.lookupMediaType(fileName),
      ),
    });

    final response = await _dioClient.dio.post(
      ApiConstants.workshopPhotos(id),
      data: formData,
    );
    return WorkshopModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<WorkshopModel> deletePhoto(String id, String photoId) async {
    final response = await _dioClient.dio.delete(
      ApiConstants.workshopPhoto(id, photoId),
    );
    return WorkshopModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<WorkshopModel> createBranch(
      String id, CreateWorkshopBranchRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.workshopBranches(id),
      data: request.toJson(),
    );
    return WorkshopModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<WorkshopModel> updateBranch(
      String id, String branchId, UpdateWorkshopBranchRequestModel request) async {
    final response = await _dioClient.dio.put(
      ApiConstants.workshopBranch(id, branchId),
      data: request.toJson(),
    );
    return WorkshopModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<WorkshopModel> deleteBranch(String id, String branchId) async {
    final response = await _dioClient.dio.delete(
      ApiConstants.workshopBranch(id, branchId),
    );
    return WorkshopModel.fromJson(response.data as Map<String, dynamic>);
  }
}
