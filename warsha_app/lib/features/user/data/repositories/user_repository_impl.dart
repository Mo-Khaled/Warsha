import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/user/data/datasources/user_remote_data_source.dart';
import 'package:warsha_app/features/user/data/models/update_profile_request_model.dart';

class UserRepository with BaseRepository {
  final UserRemoteDataSource _remoteDataSource;

  UserRepository({required UserRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, UserModel>> getMe() =>
      call(() => _remoteDataSource.getMe());

  Future<Either<Failure, UserModel>> updateProfile(
          UpdateProfileRequestModel request) =>
      call(() => _remoteDataSource.updateProfile(request));

  Future<Either<Failure, UserModel>> uploadProfilePhoto(File imageFile) =>
      call(() => _remoteDataSource.uploadProfilePhoto(imageFile));

  Future<Either<Failure, void>> deleteAccount() =>
      call(() => _remoteDataSource.deleteAccount());
}
