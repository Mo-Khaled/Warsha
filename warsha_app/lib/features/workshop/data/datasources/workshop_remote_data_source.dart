import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/workshop/data/models/create_workshop_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/set_working_hours_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/update_workshop_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/working_hours_model.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';

abstract class WorkshopRemoteDataSource {
  Future<WorkshopModel> createWorkshop(CreateWorkshopRequestModel request);
  Future<WorkshopModel> getWorkshop(String id);
  Future<WorkshopModel> getMyWorkshop();
  Future<WorkshopModel> updateWorkshop(String id, UpdateWorkshopRequestModel request);
  Future<List<WorkshopModel>> searchWorkshops({String? query, String? serviceId});
  Future<List<WorkshopModel>> getNearbyWorkshops(double lat, double lng, {double? radius});
  Future<void> toggleOpen(String id);
  Future<void> setWorkingHours(String id, SetWorkingHoursRequestModel request);
  Future<List<WorkingHoursModel>> getWorkingHours(String id);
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
  Future<WorkshopModel> updateWorkshop(
    String id,
    UpdateWorkshopRequestModel request,
  ) async {
    final response = await _dioClient.dio.put(
      ApiConstants.workshop(id),
      data: request.toJson(),
    );
    return WorkshopModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<WorkshopModel>> searchWorkshops({String? query, String? serviceId}) async {
    final response = await _dioClient.dio.get(
      ApiConstants.workshopSearch,
      queryParameters: {
        'query': ?query,
        'serviceId': ?serviceId,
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
        'radius': ?radius,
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
  Future<void> setWorkingHours(String id, SetWorkingHoursRequestModel request) async {
    await _dioClient.dio.put(
      ApiConstants.workshopWorkingHours(id),
      data: request.toJson(),
    );
  }

  @override
  Future<List<WorkingHoursModel>> getWorkingHours(String id) async {
    final response = await _dioClient.dio.get(ApiConstants.workshopWorkingHours(id));
    return (response.data as List)
        .map((e) => WorkingHoursModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
