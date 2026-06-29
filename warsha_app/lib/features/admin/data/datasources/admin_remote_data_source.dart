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
  Future<void> updateBrand(String id, AdminLookupRequestModel request);
  Future<void> deleteBrand(String id);
  Future<LookupModel> createModel(String brandId, AdminLookupRequestModel request);
  Future<void> updateModel(String id, AdminLookupRequestModel request);
  Future<void> deleteModel(String id);
  Future<LookupModel> createFuelType(AdminLookupRequestModel request);
  Future<void> updateFuelType(String id, AdminLookupRequestModel request);
  Future<void> deleteFuelType(String id);
  Future<LookupModel> createTransmissionType(AdminLookupRequestModel request);
  Future<void> updateTransmissionType(String id, AdminLookupRequestModel request);
  Future<void> deleteTransmissionType(String id);
  Future<LookupModel> createColor(AdminLookupRequestModel request);
  Future<void> updateColor(String id, AdminLookupRequestModel request);
  Future<void> deleteColor(String id);
  Future<LookupModel> createServiceCategory(AdminLookupRequestModel request);
  Future<void> updateServiceCategory(String id, AdminLookupRequestModel request);
  Future<void> deleteServiceCategory(String id);
  Future<ServiceModel> createService(AdminServiceRequestModel request);
  Future<void> updateService(String id, AdminServiceRequestModel request);
  Future<void> deleteService(String id);
  Future<LookupModel> createReminderType(AdminLookupRequestModel request);
  Future<void> updateReminderType(String id, AdminLookupRequestModel request);
  Future<void> deleteReminderType(String id);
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
      data: notes,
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

  // ── Brands ──

  @override
  Future<LookupModel> createBrand(AdminLookupRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.adminBrands,
      data: request.toJson(),
    );
    return LookupModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> updateBrand(String id, AdminLookupRequestModel request) async {
    await _dioClient.dio.put(ApiConstants.adminBrand(id), data: request.toJson());
  }

  @override
  Future<void> deleteBrand(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminBrand(id));
  }

  // ── Models ──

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
  Future<void> updateModel(String id, AdminLookupRequestModel request) async {
    await _dioClient.dio.put(ApiConstants.adminModel(id), data: request.toJson());
  }

  @override
  Future<void> deleteModel(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminModel(id));
  }

  // ── Fuel Types ──

  @override
  Future<LookupModel> createFuelType(AdminLookupRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.adminFuelTypes,
      data: request.toJson(),
    );
    return LookupModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> updateFuelType(String id, AdminLookupRequestModel request) async {
    await _dioClient.dio.put(ApiConstants.adminFuelType(id), data: request.toJson());
  }

  @override
  Future<void> deleteFuelType(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminFuelType(id));
  }

  // ── Transmission Types ──

  @override
  Future<LookupModel> createTransmissionType(AdminLookupRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.adminTransmissionTypes,
      data: request.toJson(),
    );
    return LookupModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> updateTransmissionType(String id, AdminLookupRequestModel request) async {
    await _dioClient.dio.put(ApiConstants.adminTransmissionType(id), data: request.toJson());
  }

  @override
  Future<void> deleteTransmissionType(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminTransmissionType(id));
  }

  // ── Colors ──

  @override
  Future<LookupModel> createColor(AdminLookupRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.adminColors,
      data: request.toJson(),
    );
    return LookupModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> updateColor(String id, AdminLookupRequestModel request) async {
    await _dioClient.dio.put(ApiConstants.adminColor(id), data: request.toJson());
  }

  @override
  Future<void> deleteColor(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminColor(id));
  }

  // ── Service Categories ──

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
  Future<void> updateServiceCategory(String id, AdminLookupRequestModel request) async {
    await _dioClient.dio.put(ApiConstants.adminServiceCategory(id), data: request.toJson());
  }

  @override
  Future<void> deleteServiceCategory(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminServiceCategory(id));
  }

  // ── Services ──

  @override
  Future<ServiceModel> createService(AdminServiceRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.adminServices,
      data: request.toJson(),
    );
    return ServiceModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> updateService(String id, AdminServiceRequestModel request) async {
    await _dioClient.dio.put(ApiConstants.adminService(id), data: request.toJson());
  }

  @override
  Future<void> deleteService(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminService(id));
  }

  // ── Reminder Types ──

  @override
  Future<LookupModel> createReminderType(AdminLookupRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.adminReminderTypes,
      data: request.toJson(),
    );
    return LookupModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> updateReminderType(String id, AdminLookupRequestModel request) async {
    await _dioClient.dio.put(ApiConstants.adminReminderType(id), data: request.toJson());
  }

  @override
  Future<void> deleteReminderType(String id) async {
    await _dioClient.dio.delete(ApiConstants.adminReminderType(id));
  }
}
