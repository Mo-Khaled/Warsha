import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/notification/data/datasources/notification_remote_data_source.dart';
import 'package:warsha_app/features/notification/data/models/notification_model.dart';

class NotificationRepository with BaseRepository {
  final NotificationRemoteDataSource _remoteDataSource;

  NotificationRepository({required NotificationRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, List<NotificationModel>>> getNotifications() =>
      call(() => _remoteDataSource.getNotifications());

  Future<Either<Failure, void>> markRead(String id) =>
      call(() => _remoteDataSource.markRead(id));

  Future<Either<Failure, void>> markAllRead() =>
      call(() => _remoteDataSource.markAllRead());
}
