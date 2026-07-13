import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';

abstract class ExportRemoteDataSource {
  Future<Uint8List> exportVehicleHistory(String vehicleId);
  Future<Uint8List> exportBookings();
  Future<Uint8List> exportJobs();
  Future<Uint8List> exportReviews();
}

class ExportRemoteDataSourceImpl implements ExportRemoteDataSource {
  final DioClient _dioClient;

  ExportRemoteDataSourceImpl({required DioClient dioClient}) : _dioClient = dioClient;

  Future<Uint8List> _getBytes(String path) async {
    final response = await _dioClient.dio.get<List<int>>(
      path,
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data ?? const []);
  }

  @override
  Future<Uint8List> exportVehicleHistory(String vehicleId) =>
      _getBytes(ApiConstants.exportVehicleHistory(vehicleId));

  @override
  Future<Uint8List> exportBookings() => _getBytes(ApiConstants.exportBookings);

  @override
  Future<Uint8List> exportJobs() => _getBytes(ApiConstants.exportJobs);

  @override
  Future<Uint8List> exportReviews() => _getBytes(ApiConstants.exportReviews);
}
