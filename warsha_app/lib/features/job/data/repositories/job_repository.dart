import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/job/data/datasources/job_remote_data_source.dart';
import 'package:warsha_app/features/job/data/models/job_model.dart';

class JobRepository with BaseRepository {
  final JobRemoteDataSource _remoteDataSource;

  JobRepository({required JobRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, List<JobModel>>> getWorkshopJobs() =>
      call(() => _remoteDataSource.getWorkshopJobs());

  Future<Either<Failure, List<JobModel>>> getMyJobs() =>
      call(() => _remoteDataSource.getMyJobs());

  Future<Either<Failure, JobModel>> getJob(String id) =>
      call(() => _remoteDataSource.getJob(id));

  Future<Either<Failure, void>> updateJobStatus(String id, String status) =>
      call(() => _remoteDataSource.updateJobStatus(id, status));

  Future<Either<Failure, void>> addJobNote(String id, String content) =>
      call(() => _remoteDataSource.addJobNote(id, content));
}
