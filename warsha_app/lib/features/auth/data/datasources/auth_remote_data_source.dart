import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/models/auth_response_model.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/auth/data/models/change_password_request_model.dart';
import 'package:warsha_app/features/auth/data/models/forgot_password_request_model.dart';
import 'package:warsha_app/features/auth/data/models/login_request_model.dart';
import 'package:warsha_app/features/auth/data/models/register_request_model.dart';
import 'package:warsha_app/features/auth/data/models/reset_password_request_model.dart';
import 'package:warsha_app/features/auth/data/models/verify_otp_request_model.dart';

abstract class AuthRemoteDataSource {
  Future<void> register(RegisterRequestModel request);
  Future<AuthResponseModel> verifyOtp(VerifyOtpRequestModel request);
  Future<void> resendOtp(String email);
  Future<AuthResponseModel> login(LoginRequestModel request);
  Future<void> forgotPassword(ForgotPasswordRequestModel request);
  Future<void> resetPassword(ResetPasswordRequestModel request);
  Future<UserModel> getMe();
  Future<void> logout(String refreshToken);
  Future<void> logoutAll();
  Future<void> changePassword(ChangePasswordRequestModel request);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final DioClient _dioClient;

  AuthRemoteDataSourceImpl({required DioClient dioClient})
    : _dioClient = dioClient;

  @override
  Future<void> register(RegisterRequestModel request) async {
    await _dioClient.dio.post(ApiConstants.register, data: request.toJson());
  }

  @override
  Future<AuthResponseModel> verifyOtp(VerifyOtpRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.verifyOtp,
      data: request.toJson(),
    );
    return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> resendOtp(String email) async {
    await _dioClient.dio.post(ApiConstants.resendOtp, data: {'email': email});
  }

  @override
  Future<AuthResponseModel> login(LoginRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.login,
      data: request.toJson(),
    );
    return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> forgotPassword(ForgotPasswordRequestModel request) async {
    await _dioClient.dio.post(
      ApiConstants.forgotPassword,
      data: request.toJson(),
    );
  }

  @override
  Future<void> resetPassword(ResetPasswordRequestModel request) async {
    await _dioClient.dio.post(
      ApiConstants.resetPassword,
      data: request.toJson(),
    );
  }

  @override
  Future<UserModel> getMe() async {
    final response = await _dioClient.dio.get(ApiConstants.userMe);
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> logout(String refreshToken) async {
    await _dioClient.dio.post(
      ApiConstants.logout,
      data: {'refreshToken': refreshToken},
    );
  }

  @override
  Future<void> logoutAll() async {
    await _dioClient.dio.post(ApiConstants.logoutAll);
  }

  @override
  Future<void> changePassword(ChangePasswordRequestModel request) async {
    await _dioClient.dio.post(
      ApiConstants.changePassword,
      data: request.toJson(),
    );
  }
}
