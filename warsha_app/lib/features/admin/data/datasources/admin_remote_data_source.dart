import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/admin/data/models/admin_request_models.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';

abstract class AdminRemoteDataSource {
  // Users
  Future<List<UserModel>> getUsers();
  Future<void> disableUser(String id);
  Future<void> enableUser(String id);

  // Workshops
  Future<List<WorkshopModel>> getWorkshops();
  Future<List<WorkshopModel>> getPendingWorkshops();
  Future<void> approveWorkshop(String id);
  Future<void> rejectWorkshop(String id, String notes);
  Future<void> suspendWorkshop(String id);
  Future<void> restoreWorkshop(String id);

  // Pending Updates
  Future<List<WorkshopPendingUpdateModel>> getPendingUpdates();
  Future<void> approveUpdate(String id);
  Future<void> rejectUpdate(String id);

  // Reviews
  Future<void> deleteReview(String id);

  // Broadcast
  Future<void> broadcastNotification(AdminBroadcastRequestModel request);

  // Lookups CRUD
  Future<LookupModel> createBrand(AdminLookupRequestModel request);
  Future<void> deleteBrand(String id);
  Future<LookupModel> createModel(String brandId, AdminLookupRequestModel request);
  Future<void> deleteModel(String id);
  Future<LookupModel> createColor(AdminLookupRequestModel request);
  Future<void> deleteColor(String id);
  Future<LookupModel> createServiceCategory(AdminLookupRequestModel request);
  Future<void> deleteServiceCategory(String id);
  Future<ServiceModel> createService(AdminServiceRequestModel request);
  Future<void> deleteService(String id);
}

class AdminRemoteDataSourceImpl implements AdminRemoteDataSource {
  final DioClient _dioClient;

  AdminRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  // ── Users ──

  @override
  Future<List<UserModel>> getUsers() async {
    final response = await _dioClient.dio.get(ApiConstants.adminUsers);
    return (response.data as List)
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> disableUser(String id) async {
    await _dioClient.dio.post(ApiConstants.adminDisableUser(id));
  }

  @override
  Future<void> enableUser(String id) async {
    await _dioClient.dio.post(ApiConstants.adminEnableUser(id));
  }

  // ── Workshops ──

  @override
  Future<List<WorkshopModel>> getWorkshops() async {
    final response = await _dioClient.dio.get(ApiConstants.adminWorkshops);
    return (response.data as List)
        .map((e) => WorkshopModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<WorkshopModel>> getPendingWorkshops() async {
    final response =
        await _dioClient.dio.get(ApiConstants.adminPendingWorkshops);
    return (response.data as List)
        .map((e) => WorkshopModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> approveWorkshop(String id) async {
    await _dioClient.dio.post(ApiConstants.adminApproveWorkshop(id));
  }

  @override
  Future<void> rejectWorkshop(String id, String notes) async {
    await _dioClient.dio.post(
      ApiConstants.adminRejectWorkshop(id),
      data: {'notes': notes},
    );
  }

  @override
  Future<void> suspendWorkshop(String id) async {
    await _dioClient.dio.post(ApiConstants.adminSuspendWorkshop(id));
  }

  @override
  Future<void> restoreWorkshop(String id) async {
    await _dioClient.dio.post(ApiConstants.adminRestoreWorkshop(id));
  }

  // ── Pending Updates ──

  @override
  Future<List<WorkshopPendingUpdateModel>> getPendingUpdates() async {
    final response =
        await _dioClient.dio.get(ApiConstants.adminPendingUpdates);
    return (response.data as List)
        .map((e) =>
            WorkshopPendingUpdateModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> approveUpdate(String id) async {
    await _dioClient.dio.post(ApiConstants.adminApproveUpdate(id));
  }

  @override
  Future<void> rejectUpdate(String id) async {
    await _dioClient.dio.post(ApiConstants.adminRejectUpdate(id));
  }

  // ── Reviews ──

  @override
  Future<void> deleteReview(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminDeleteReview(id));
  }

  // ── Broadcast ──

  @override
  Future<void> broadcastNotification(
      AdminBroadcastRequestModel request) async {
    await _dioClient.dio.post(
      ApiConstants.adminBroadcast,
      data: request.toJson(),
    );
  }

  // ── Lookups CRUD ──

  @override
  Future<LookupModel> createBrand(AdminLookupRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.adminBrands,
      data: request.toJson(),
    );
    return LookupModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteBrand(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminBrand(id));
  }

  @override
  Future<LookupModel> createModel(
      String brandId, AdminLookupRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.adminBrandModels(brandId),
      data: request.toJson(),
    );
    return LookupModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteModel(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminModel(id));
  }

  @override
  Future<LookupModel> createColor(AdminLookupRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.adminColors,
      data: request.toJson(),
    );
    return LookupModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteColor(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminColor(id));
  }

  @override
  Future<LookupModel> createServiceCategory(
      AdminLookupRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.adminServiceCategories,
      data: request.toJson(),
    );
    return LookupModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteServiceCategory(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminServiceCategory(id));
  }

  @override
  Future<ServiceModel> createService(AdminServiceRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.adminServices,
      data: request.toJson(),
    );
    return ServiceModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteService(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminService(id));
  }
}
