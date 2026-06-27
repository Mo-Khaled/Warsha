import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/job/data/models/job_model.dart';

abstract class JobRemoteDataSource {
  Future<List<JobModel>> getWorkshopJobs();
  Future<List<JobModel>> getMyJobs();
  Future<JobModel> getJob(String id);
  Future<void> updateJobStatus(String id, String status);
  Future<void> addJobNote(String id, String content);
}

class JobRemoteDataSourceImpl implements JobRemoteDataSource {
  final DioClient _dioClient;

  JobRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<List<JobModel>> getWorkshopJobs() async {
    final response = await _dioClient.dio.get(ApiConstants.workshopJobs);
    return (response.data as List)
        .map((e) => JobModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<JobModel>> getMyJobs() async {
    final response = await _dioClient.dio.get(ApiConstants.myJobs);
    return (response.data as List)
        .map((e) => JobModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<JobModel> getJob(String id) async {
    final response = await _dioClient.dio.get(ApiConstants.job(id));
    return JobModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> updateJobStatus(String id, String status) async {
    await _dioClient.dio.patch(
      ApiConstants.jobStatus(id),
      data: {'status': status},
    );
  }

  @override
  Future<void> addJobNote(String id, String content) async {
    await _dioClient.dio.post(
      ApiConstants.jobNotes(id),
      data: {'content': content},
    );
  }
}
