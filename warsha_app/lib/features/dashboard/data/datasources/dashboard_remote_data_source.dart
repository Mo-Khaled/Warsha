import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/dashboard/data/models/dashboard_model.dart';

abstract class DashboardRemoteDataSource {
  Future<CustomerDashboardModel> getCustomerDashboard();
  Future<WorkshopDashboardModel> getWorkshopDashboard();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final DioClient _dioClient;

  DashboardRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<CustomerDashboardModel> getCustomerDashboard() async {
    final response = await _dioClient.dio.get(ApiConstants.customerDashboard);
    return CustomerDashboardModel.fromJson(
        response.data as Map<String, dynamic>);
  }

  @override
  Future<WorkshopDashboardModel> getWorkshopDashboard() async {
    final response = await _dioClient.dio.get(ApiConstants.workshopDashboard);
    return WorkshopDashboardModel.fromJson(
        response.data as Map<String, dynamic>);
  }
}
