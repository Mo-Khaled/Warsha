import 'dart:async';
import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/error/auth_error_codes.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/core/storage/secure_storage.dart';
import 'package:warsha_app/features/auth/data/models/forgot_password_request_model.dart';
import 'package:warsha_app/features/auth/data/models/login_request_model.dart';
import 'package:warsha_app/features/auth/data/models/register_request_model.dart';
import 'package:warsha_app/features/auth/data/models/reset_password_request_model.dart';
import 'package:warsha_app/features/auth/data/models/verify_otp_request_model.dart';
import 'package:warsha_app/features/auth/data/repositories/auth_repository_impl.dart';

// â”€â”€ Events â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  const LoginRequested({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class RegisterRequested extends AuthEvent {
  final String fullName;
  final String? nameAr;
  final String email;
  final String? phone;
  final String password;
  final String role;
  const RegisterRequested({
    required this.fullName,
    this.nameAr,
    required this.email,
    this.phone,
    required this.password,
    required this.role,
  });
  @override
  List<Object?> get props => [fullName, nameAr, email, phone, password, role];
}

class VerifyOtpRequested extends AuthEvent {
  final String email;
  final String otp;
  const VerifyOtpRequested({required this.email, required this.otp});
  @override
  List<Object?> get props => [email, otp];
}

class ResendOtpRequested extends AuthEvent {
  final String email;
  const ResendOtpRequested({required this.email});
  @override
  List<Object?> get props => [email];
}

class ForgotPasswordRequested extends AuthEvent {
  final String email;
  const ForgotPasswordRequested({required this.email});
  @override
  List<Object?> get props => [email];
}

class ResetPasswordRequested extends AuthEvent {
  final String email;
  final String code;
  final String newPassword;
  const ResetPasswordRequested({
    required this.email,
    required this.code,
    required this.newPassword,
  });
  @override
  List<Object?> get props => [email, code, newPassword];
}

class CancelVerificationRequested extends AuthEvent {}

class LogoutRequested extends AuthEvent {}

// Fired after a successful profile edit (UserCubit.updateProfile) so
// AuthBloc's cached AuthUser — used by screens like the dashboard that
// don't read from UserCubit — reflects the change without a fresh login.
class AuthUserRefreshed extends AuthEvent {
  final UserModel user;
  const AuthUserRefreshed(this.user);
  @override
  List<Object?> get props => [user];
}

// Internal event â€” fired when the auth interceptor clears tokens on 401/403.
class _AuthExpired extends AuthEvent {}

// â”€â”€ States â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final AuthUser user;
  const Authenticated(this.user);
  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {}

class OtpRequired extends AuthState {
  final String email;
  const OtpRequired(this.email);
  @override
  List<Object?> get props => [email];
}

class AuthError extends AuthState {
  final String message;
  final String? code;
  const AuthError(this.message, {this.code});
  @override
  List<Object?> get props => [message, code];
}

class PasswordResetCodeSent extends AuthState {
  final String email;
  const PasswordResetCodeSent(this.email);
  @override
  List<Object?> get props => [email];
}

class PasswordResetSuccess extends AuthState {}

// â”€â”€ Auth User (lightweight model for state) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class AuthUser extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String? nameAr;
  final String role;
  final String? photoUrl;

  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.nameAr,
    required this.role,
    this.photoUrl,
  });

  factory AuthUser.fromUserModel(UserModel model) => AuthUser(
    id: model.id,
    email: model.email,
    fullName: model.fullName,
    nameAr: model.nameAr,
    role: model.role,
    photoUrl: model.profileImage,
  );

  @override
  List<Object?> get props => [id, email, fullName, nameAr, role, photoUrl];
}

// â”€â”€ Bloc â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final SecureStorage _secureStorage;
  late final StreamSubscription<void> _authExpiredSub;

  AuthBloc({
    required AuthRepository authRepository,
    required SecureStorage secureStorage,
  }) : _authRepository = authRepository,
       _secureStorage = secureStorage,
       super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheck);
    on<LoginRequested>(_onLogin);
    on<RegisterRequested>(_onRegister);
    on<VerifyOtpRequested>(_onVerifyOtp);
    on<ResendOtpRequested>(_onResendOtp);
    on<CancelVerificationRequested>(_onCancelVerification);
    on<ForgotPasswordRequested>(_onForgotPassword);
    on<ResetPasswordRequested>(_onResetPassword);
    on<LogoutRequested>(_onLogout);
    on<AuthUserRefreshed>(_onAuthUserRefreshed);
    on<_AuthExpired>((_, emit) => emit(Unauthenticated()));

    // React to token expiry triggered by the auth interceptor so the router
    // redirects to the login screen without requiring the interceptor to know
    // about the AuthBloc. Using add() instead of emit() keeps the event in the
    // bloc queue and avoids the @visibleForTesting emit restriction.
    _authExpiredSub = SecureStorage.authExpiredStream.listen((_) {
      if (state is Authenticated) add(_AuthExpired());
    });
  }

  @override
  Future<void> close() {
    _authExpiredSub.cancel();
    return super.close();
  }

  Future<void> _onAuthCheck(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    final pendingEmail = await _secureStorage.getPendingVerificationEmail();
    if (pendingEmail != null && pendingEmail.isNotEmpty) {
      emit(OtpRequired(pendingEmail));
      return;
    }

    final token = await _secureStorage.getAccessToken();
    if (token == null) {
      emit(Unauthenticated());
      return;
    }

    final cachedJson = await _secureStorage.getUserInfo();
    if (cachedJson != null) {
      try {
        final user = UserModel.fromJson(
          jsonDecode(cachedJson) as Map<String, dynamic>,
        );
        emit(Authenticated(AuthUser.fromUserModel(user)));
        _refreshUserInBackground();
        return;
      } catch (_) {}
    }

    final result = await _authRepository.getMe();
    await result.fold(
      (_) async {
        await _secureStorage.clearAll();
        emit(Unauthenticated());
      },
      (user) async {
        await _secureStorage.saveUserInfo(jsonEncode(user.toJson()));
        emit(Authenticated(AuthUser.fromUserModel(user)));
      },
    );
  }

  Future<void> _refreshUserInBackground() async {
    final result = await _authRepository.getMe();
    await result.fold((_) async {}, (user) async {
      add(AuthUserRefreshed(user));
    });
  }

  Future<void> _onAuthUserRefreshed(
    AuthUserRefreshed event,
    Emitter<AuthState> emit,
  ) async {
    if (state is! Authenticated) return;

    await _secureStorage.saveUserInfo(jsonEncode(event.user.toJson()));
    emit(Authenticated(AuthUser.fromUserModel(event.user)));
  }

  Future<void> _onLogin(LoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _authRepository.login(
      LoginRequestModel(email: event.email, password: event.password),
    );
    await result.fold(
      (failure) async {
        if (_isEmailNotVerified(failure.message)) {
          await _secureStorage.savePendingVerificationEmail(event.email);
          emit(OtpRequired(event.email));
          return;
        }
        if (failure is ForbiddenFailure &&
            failure.code == AuthErrorCodes.accountDisabled) {
          emit(
            AuthError(failure.message, code: AuthErrorCodes.accountDisabled),
          );
          return;
        }
        emit(AuthError(failure.message));
      },
      (authResponse) async {
        await _secureStorage.clearPendingVerificationEmail();
        await _secureStorage.saveAccessToken(authResponse.accessToken);
        await _secureStorage.saveRefreshToken(authResponse.refreshToken);
        await _secureStorage.saveUserRole(authResponse.user.role);
        await _secureStorage.saveUserInfo(
          jsonEncode(authResponse.user.toJson()),
        );
        emit(Authenticated(AuthUser.fromUserModel(authResponse.user)));
      },
    );
  }

  Future<void> _onRegister(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.register(
      RegisterRequestModel(
        fullName: event.fullName,
        nameAr: event.nameAr,
        email: event.email,
        password: event.password,
        phone: event.phone,
        role: event.role,
      ),
    );
    await result.fold(
      (failure) async {
        // Route business-validation conflicts to the relevant field using the
        // backend error code (not message strings). Anything else falls through
        // to a generic AuthError, which the UI surfaces via Snackbar.
        if (failure is ConflictFailure &&
            failure.code == AuthErrorCodes.phoneAlreadyExists) {
          emit(
            const AuthError(
              'This phone number is already associated with an existing '
              'account. Please sign in or use a different phone number.',
              code: AuthErrorCodes.phoneAlreadyExists,
            ),
          );
        } else if (failure is ConflictFailure &&
            failure.code == AuthErrorCodes.emailAlreadyExists) {
          emit(
            const AuthError(
              'This email address is already associated with an existing '
              'account. Please sign in or use a different email.',
              code: AuthErrorCodes.emailAlreadyExists,
            ),
          );
        } else {
          emit(
            AuthError(
              failure.message,
              code: failure is ConflictFailure ? failure.code : null,
            ),
          );
        }
      },
      (_) async {
        await _secureStorage.savePendingVerificationEmail(event.email);
        emit(OtpRequired(event.email));
      },
    );
  }

  Future<void> _onVerifyOtp(
    VerifyOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.verifyOtp(
      VerifyOtpRequestModel(email: event.email, otp: event.otp),
    );
    await result.fold((failure) async => emit(AuthError(failure.message)), (
      authResponse,
    ) async {
      await _secureStorage.clearPendingVerificationEmail();
      await _secureStorage.saveAccessToken(authResponse.accessToken);
      await _secureStorage.saveRefreshToken(authResponse.refreshToken);
      await _secureStorage.saveUserRole(authResponse.user.role);
      await _secureStorage.saveUserInfo(jsonEncode(authResponse.user.toJson()));
      emit(Authenticated(AuthUser.fromUserModel(authResponse.user)));
    });
  }

  Future<void> _onResendOtp(
    ResendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _authRepository.resendOtp(event.email);
    result.fold((failure) => emit(AuthError(failure.message)), (_) {});
  }

  Future<void> _onCancelVerification(
    CancelVerificationRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _secureStorage.clearPendingVerificationEmail();
    emit(Unauthenticated());
  }

  Future<void> _onForgotPassword(
    ForgotPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.forgotPassword(
      ForgotPasswordRequestModel(email: event.email),
    );
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(PasswordResetCodeSent(event.email)),
    );
  }

  Future<void> _onResetPassword(
    ResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authRepository.resetPassword(
      ResetPasswordRequestModel(
        email: event.email,
        code: event.code,
        newPassword: event.newPassword,
      ),
    );
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(PasswordResetSuccess()),
    );
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    final refreshToken = await _secureStorage.getRefreshToken();
    if (refreshToken != null) {
      await _authRepository.logout(refreshToken);
    }
    await _secureStorage.clearAll();
    emit(Unauthenticated());
  }

  bool _isEmailNotVerified(String message) =>
      message.toLowerCase().contains('email not verified');
}
