import 'dart:io';

import 'package:dio/dio.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/user/data/models/update_profile_request_model.dart';

abstract class UserRemoteDataSource {
  Future<UserModel> getMe();
  Future<UserModel> updateProfile(UpdateProfileRequestModel request);
  Future<UserModel> uploadProfilePhoto(File imageFile);
  Future<void> deleteAccount();
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final DioClient _dioClient;

  UserRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<UserModel> getMe() async {
    final response = await _dioClient.dio.get(ApiConstants.userMe);
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserModel> updateProfile(UpdateProfileRequestModel request) async {
    final response = await _dioClient.dio.put(
      ApiConstants.userProfile,
      data: request.toJson(),
    );
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserModel> uploadProfilePhoto(File imageFile) async {
    final response = await _dioClient.dio.post(
      ApiConstants.userProfilePhoto,
      data: FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.uri.pathSegments.last,
        ),
      }),
      options: Options(contentType: 'multipart/form-data'),
    );
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteAccount() async {
    await _dioClient.dio.delete(ApiConstants.userAccount);
  }
}
