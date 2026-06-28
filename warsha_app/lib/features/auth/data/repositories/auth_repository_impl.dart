import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/models/auth_response_model.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:warsha_app/features/auth/data/models/change_password_request_model.dart';
import 'package:warsha_app/features/auth/data/models/forgot_password_request_model.dart';
import 'package:warsha_app/features/auth/data/models/login_request_model.dart';
import 'package:warsha_app/features/auth/data/models/register_request_model.dart';
import 'package:warsha_app/features/auth/data/models/reset_password_request_model.dart';
import 'package:warsha_app/features/auth/data/models/verify_otp_request_model.dart';

class AuthRepository with BaseRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepository({required AuthRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, void>> register(RegisterRequestModel request) =>
      call(() => _remoteDataSource.register(request));

  Future<Either<Failure, AuthResponseModel>> verifyOtp(
    VerifyOtpRequestModel request,
  ) => call(() => _remoteDataSource.verifyOtp(request));

  Future<Either<Failure, void>> resendOtp(String email) =>
      call(() => _remoteDataSource.resendOtp(email));

  Future<Either<Failure, AuthResponseModel>> login(LoginRequestModel request) =>
      call(() => _remoteDataSource.login(request));

  Future<Either<Failure, void>> forgotPassword(
    ForgotPasswordRequestModel request,
  ) => call(() => _remoteDataSource.forgotPassword(request));

  Future<Either<Failure, void>> resetPassword(
    ResetPasswordRequestModel request,
  ) => call(() => _remoteDataSource.resetPassword(request));

  Future<Either<Failure, UserModel>> getMe() =>
      call(() => _remoteDataSource.getMe());

  Future<Either<Failure, void>> logout(String refreshToken) =>
      call(() => _remoteDataSource.logout(refreshToken));

  Future<Either<Failure, void>> logoutAll() =>
      call(() => _remoteDataSource.logoutAll());

  Future<Either<Failure, void>> changePassword(
    ChangePasswordRequestModel request,
  ) => call(() => _remoteDataSource.changePassword(request));
}
