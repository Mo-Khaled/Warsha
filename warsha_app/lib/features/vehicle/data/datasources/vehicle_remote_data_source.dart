import 'dart:io';

import 'package:dio/dio.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/vehicle/data/models/create_vehicle_request_model.dart';
import 'package:warsha_app/features/vehicle/data/models/update_vehicle_request_model.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';

abstract class VehicleRemoteDataSource {
  Future<List<VehicleModel>> getVehicles();
  Future<VehicleModel> getVehicle(String id);
  Future<VehicleModel> createVehicle(CreateVehicleRequestModel request);
  Future<VehicleModel> updateVehicle(
    String id,
    UpdateVehicleRequestModel request,
  );
  Future<void> updateMileage(String id, int mileage);
  Future<VehicleModel> uploadPhoto(String id, File imageFile);
  Future<VehicleModel> deletePhoto(String id);
  Future<void> deleteVehicle(String id);
}

class VehicleRemoteDataSourceImpl implements VehicleRemoteDataSource {
  final DioClient _dioClient;

  VehicleRemoteDataSourceImpl({required DioClient dioClient})
    : _dioClient = dioClient;

  @override
  Future<List<VehicleModel>> getVehicles() async {
    final response = await _dioClient.dio.get(ApiConstants.vehicles);
    return (response.data as List)
        .map((e) => VehicleModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<VehicleModel> getVehicle(String id) async {
    final response = await _dioClient.dio.get(ApiConstants.vehicle(id));
    return VehicleModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<VehicleModel> createVehicle(CreateVehicleRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.vehicles,
      data: request.toJson(),
    );
    return VehicleModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<VehicleModel> updateVehicle(
    String id,
    UpdateVehicleRequestModel request,
  ) async {
    final response = await _dioClient.dio.put(
      ApiConstants.vehicle(id),
      data: request.toJson(),
    );
    return VehicleModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> updateMileage(String id, int mileage) async {
    await _dioClient.dio.patch(ApiConstants.vehicleMileage(id), data: mileage);
  }

  @override
  Future<VehicleModel> uploadPhoto(String id, File imageFile) async {
    final response = await _dioClient.dio.post(
      ApiConstants.vehiclePhoto(id),
      data: FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.uri.pathSegments.last,
        ),
      }),
      options: Options(contentType: 'multipart/form-data'),
    );
    return VehicleModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<VehicleModel> deletePhoto(String id) async {
    final response = await _dioClient.dio.delete(ApiConstants.vehiclePhoto(id));
    return VehicleModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteVehicle(String id) async {
    await _dioClient.dio.delete(ApiConstants.vehicle(id));
  }
}
