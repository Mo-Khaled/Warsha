import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/models/auth_response_model.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/core/storage/secure_storage.dart';
import 'package:warsha_app/features/auth/data/models/login_request_model.dart';
import 'package:warsha_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSecureStorage extends Mock implements SecureStorage {}

// ── Fixtures ────────────────────────────────────────────────────────────────

final _fakeUser = UserModel(
  id: 'u1',
  email: 'test@example.com',
  fullName: 'Test User',
  role: 'CUSTOMER',
  emailVerified: true,
  isActive: true,
  createdAt: DateTime(2025, 1, 1),
);

final _fakeAuthResponse = AuthResponseModel(
  accessToken: 'access-token',
  refreshToken: 'refresh-token',
  user: _fakeUser,
);

final _arabicNameUser = UserModel(
  id: 'u1',
  email: 'test@example.com',
  fullName: 'Ahmed Karim',
  nameAr: 'احمد كريم',
  role: 'CUSTOMER',
  emailVerified: true,
  isActive: true,
  createdAt: DateTime(2025, 1, 1),
);

// ── Tests ────────────────────────────────────────────────────────────────────

void main() {
  late MockAuthRepository mockRepo;
  late MockSecureStorage mockStorage;

  setUpAll(() {
    registerFallbackValue(const LoginRequestModel(email: '', password: ''));
  });

  setUp(() {
    mockRepo = MockAuthRepository();
    mockStorage = MockSecureStorage();

    // Stub all SecureStorage writes used by _onLogin so they don't throw.
    when(
      () => mockStorage.clearPendingVerificationEmail(),
    ).thenAnswer((_) async {});
    when(() => mockStorage.saveAccessToken(any())).thenAnswer((_) async {});
    when(() => mockStorage.saveRefreshToken(any())).thenAnswer((_) async {});
    when(() => mockStorage.saveUserRole(any())).thenAnswer((_) async {});
    when(() => mockStorage.saveUserInfo(any())).thenAnswer((_) async {});
    when(
      () => mockStorage.savePendingVerificationEmail(any()),
    ).thenAnswer((_) async {});
    when(() => mockStorage.getAccessToken()).thenAnswer((_) async => null);
  });

  AuthBloc buildBloc() =>
      AuthBloc(authRepository: mockRepo, secureStorage: mockStorage);

  // ── LoginRequested ─────────────────────────────────────────────────────────

  group('LoginRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Authenticated] on success',
      build: buildBloc,
      act: (bloc) {
        when(
          () => mockRepo.login(any()),
        ).thenAnswer((_) async => Right(_fakeAuthResponse));
        bloc.add(
          const LoginRequested(
            email: 'test@example.com',
            password: 'password123',
          ),
        );
      },
      expect: () => [
        isA<AuthLoading>(),
        isA<Authenticated>().having(
          (s) => s.user.email,
          'email',
          'test@example.com',
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] on server failure',
      build: buildBloc,
      act: (bloc) {
        when(() => mockRepo.login(any())).thenAnswer(
          (_) async => const Left(ServerFailure('Invalid credentials')),
        );
        bloc.add(
          const LoginRequested(email: 'test@example.com', password: 'wrong'),
        );
      },
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthError>().having(
          (s) => s.message,
          'message',
          'Invalid credentials',
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, OtpRequired] when email is not verified',
      build: buildBloc,
      act: (bloc) {
        when(() => mockRepo.login(any())).thenAnswer(
          (_) async => const Left(
            ServerFailure('Email not verified. Please verify your email.'),
          ),
        );
        bloc.add(
          const LoginRequested(
            email: 'unverified@example.com',
            password: 'password123',
          ),
        );
      },
      expect: () => [
        isA<AuthLoading>(),
        isA<OtpRequired>().having(
          (s) => s.email,
          'email',
          'unverified@example.com',
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] on network failure',
      build: buildBloc,
      act: (bloc) {
        when(
          () => mockRepo.login(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
        bloc.add(
          const LoginRequested(
            email: 'test@example.com',
            password: 'password123',
          ),
        );
      },
      expect: () => [isA<AuthLoading>(), isA<AuthError>()],
    );
  });

  group('AuthUserRefreshed', () {
    blocTest<AuthBloc, AuthState>(
      'updates the authenticated user and persists the authoritative profile',
      build: buildBloc,
      act: (bloc) async {
        when(
          () => mockRepo.login(any()),
        ).thenAnswer((_) async => Right(_fakeAuthResponse));
        bloc.add(
          const LoginRequested(
            email: 'test@example.com',
            password: 'password123',
          ),
        );
        await bloc.stream.firstWhere((state) => state is Authenticated);

        bloc.add(AuthUserRefreshed(_arabicNameUser));
      },
      expect: () => [
        isA<AuthLoading>(),
        isA<Authenticated>(),
        isA<Authenticated>().having(
          (state) => state.user.nameAr,
          'Arabic name',
          'احمد كريم',
        ),
      ],
      verify: (_) {
        final savedProfiles = verify(
          () => mockStorage.saveUserInfo(captureAny()),
        ).captured.cast<String>();
        expect(savedProfiles.last, contains('"nameAr":"احمد كريم"'));
      },
    );
  });

  // ── LogoutRequested ────────────────────────────────────────────────────────

  group('LogoutRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits Unauthenticated on logout',
      build: buildBloc,
      setUp: () {
        when(
          () => mockRepo.logout(any()),
        ).thenAnswer((_) async => const Right(null));
        when(
          () => mockStorage.getRefreshToken(),
        ).thenAnswer((_) async => 'refresh-token');
        when(() => mockStorage.clearAll()).thenAnswer((_) async {});
      },
      act: (bloc) => bloc.add(LogoutRequested()),
      expect: () => [isA<Unauthenticated>()],
    );
  });
}
