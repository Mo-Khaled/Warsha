import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/network/dio_client.dart';

abstract class LookupRemoteDataSource {
  Future<List<LookupModel>> getBrands();
  Future<List<VehicleModelLookup>> getModels(String brandId);
  Future<List<LookupModel>> getFuelTypes();
  Future<List<LookupModel>> getTransmissionTypes();
  Future<List<LookupModel>> getColors();
  Future<List<LookupModel>> getServiceCategories();
  Future<List<ServiceModel>> getServices();
  Future<List<LookupModel>> getReminderTypes();
}

class LookupRemoteDataSourceImpl implements LookupRemoteDataSource {
  final DioClient _dioClient;

  LookupRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<List<LookupModel>> getBrands() async {
    final response = await _dioClient.dio.get(ApiConstants.brands);
    return (response.data as List)
        .map((e) => LookupModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<VehicleModelLookup>> getModels(String brandId) async {
    final response =
        await _dioClient.dio.get(ApiConstants.brandModels(brandId));
    return (response.data as List)
        .map((e) => VehicleModelLookup.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<LookupModel>> getFuelTypes() async {
    final response = await _dioClient.dio.get(ApiConstants.fuelTypes);
    return (response.data as List)
        .map((e) => LookupModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<LookupModel>> getTransmissionTypes() async {
    final response = await _dioClient.dio.get(ApiConstants.transmissionTypes);
    return (response.data as List)
        .map((e) => LookupModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<LookupModel>> getColors() async {
    final response = await _dioClient.dio.get(ApiConstants.colors);
    return (response.data as List)
        .map((e) => LookupModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<LookupModel>> getServiceCategories() async {
    final response = await _dioClient.dio.get(ApiConstants.serviceCategories);
    return (response.data as List)
        .map((e) => LookupModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<ServiceModel>> getServices() async {
    final response = await _dioClient.dio.get(ApiConstants.services);
    return (response.data as List)
        .map((e) => ServiceModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<LookupModel>> getReminderTypes() async {
    final response = await _dioClient.dio.get(ApiConstants.reminderTypes);
    return (response.data as List)
        .map((e) => LookupModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
