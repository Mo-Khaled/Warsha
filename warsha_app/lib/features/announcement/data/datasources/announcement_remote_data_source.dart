import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/announcement/data/models/announcement_model.dart';

abstract class AnnouncementRemoteDataSource {
  Future<List<AnnouncementModel>> getAnnouncements({String? type});
}

class AnnouncementRemoteDataSourceImpl implements AnnouncementRemoteDataSource {
  final DioClient _dioClient;

  AnnouncementRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<List<AnnouncementModel>> getAnnouncements({String? type}) async {
    final response = await _dioClient.dio.get(
      ApiConstants.announcements,
      queryParameters: type != null ? {'type': type} : null,
    );
    return (response.data as List)
        .map((e) => AnnouncementModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
