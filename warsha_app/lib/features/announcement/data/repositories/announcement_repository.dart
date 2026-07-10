import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/announcement/data/datasources/announcement_remote_data_source.dart';
import 'package:warsha_app/features/announcement/data/models/announcement_model.dart';

class AnnouncementRepository with BaseRepository {
  final AnnouncementRemoteDataSource _remoteDataSource;

  AnnouncementRepository({required AnnouncementRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, List<AnnouncementModel>>> getAnnouncements({String? type}) =>
      call(() => _remoteDataSource.getAnnouncements(type: type));
}
