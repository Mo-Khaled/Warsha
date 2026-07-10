import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/announcement/data/models/announcement_model.dart';
import 'package:warsha_app/features/announcement/data/models/workshop_announcement_request_model.dart';

abstract class AnnouncementRemoteDataSource {
  Future<List<AnnouncementModel>> getAnnouncements({
    String? type,
    String? workshopId,
  });
  Future<List<AnnouncementModel>> getMyAnnouncements();
  Future<AnnouncementModel> createMyAnnouncement(
    WorkshopAnnouncementRequestModel request,
  );
  Future<AnnouncementModel> updateMyAnnouncement(
    String id,
    WorkshopAnnouncementRequestModel request,
  );
  Future<void> deleteMyAnnouncement(String id);
}

class AnnouncementRemoteDataSourceImpl implements AnnouncementRemoteDataSource {
  final DioClient _dioClient;

  AnnouncementRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<List<AnnouncementModel>> getAnnouncements({
    String? type,
    String? workshopId,
  }) async {
    final response = await _dioClient.dio.get(
      ApiConstants.announcements,
      queryParameters: {
        'type': ?type,
        'workshopId': ?workshopId,
      },
    );
    return (response.data as List)
        .map((e) => AnnouncementModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AnnouncementModel>> getMyAnnouncements() async {
    final response = await _dioClient.dio.get(ApiConstants.myAnnouncements);
    return (response.data as List)
        .map((e) => AnnouncementModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<AnnouncementModel> createMyAnnouncement(
    WorkshopAnnouncementRequestModel request,
  ) async {
    final response = await _dioClient.dio.post(
      ApiConstants.myAnnouncements,
      data: request.toJson(),
    );
    return AnnouncementModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<AnnouncementModel> updateMyAnnouncement(
    String id,
    WorkshopAnnouncementRequestModel request,
  ) async {
    final response = await _dioClient.dio.put(
      ApiConstants.myAnnouncement(id),
      data: request.toJson(),
    );
    return AnnouncementModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteMyAnnouncement(String id) async {
    await _dioClient.dio.delete(ApiConstants.myAnnouncement(id));
  }
}
