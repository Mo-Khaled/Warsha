import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/notification/data/models/notification_model.dart';

abstract class NotificationRemoteDataSource {
  Future<List<NotificationModel>> getNotifications();
  Future<NotificationModel> getNotification(String id);
  Future<void> markRead(String id);
  Future<void> markAllRead();
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final DioClient _dioClient;

  NotificationRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<List<NotificationModel>> getNotifications() async {
    final response = await _dioClient.dio.get(ApiConstants.notifications);
    return (response.data as List)
        .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<NotificationModel> getNotification(String id) async {
    final response = await _dioClient.dio.get(ApiConstants.notification(id));
    return NotificationModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> markRead(String id) async {
    await _dioClient.dio.post(ApiConstants.notificationRead(id));
  }

  @override
  Future<void> markAllRead() async {
    await _dioClient.dio.post(ApiConstants.notificationReadAll);
  }
}
