import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/announcement/data/datasources/announcement_remote_data_source.dart';
import 'package:warsha_app/features/announcement/data/models/announcement_model.dart';
import 'package:warsha_app/features/announcement/data/models/workshop_announcement_request_model.dart';

class AnnouncementRepository with BaseRepository {
  final AnnouncementRemoteDataSource _remoteDataSource;

  AnnouncementRepository({required AnnouncementRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, List<AnnouncementModel>>> getAnnouncements({
    String? type,
    String? workshopId,
  }) => call(() => _remoteDataSource.getAnnouncements(
        type: type,
        workshopId: workshopId,
      ));

  Future<Either<Failure, List<AnnouncementModel>>> getMyAnnouncements() =>
      call(() => _remoteDataSource.getMyAnnouncements());

  Future<Either<Failure, AnnouncementModel>> createMyAnnouncement(
    WorkshopAnnouncementRequestModel request,
  ) => call(() => _remoteDataSource.createMyAnnouncement(request));

  Future<Either<Failure, AnnouncementModel>> updateMyAnnouncement(
    String id,
    WorkshopAnnouncementRequestModel request,
  ) => call(() => _remoteDataSource.updateMyAnnouncement(id, request));

  Future<Either<Failure, void>> deleteMyAnnouncement(String id) =>
      call(() => _remoteDataSource.deleteMyAnnouncement(id));
}
