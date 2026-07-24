import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/data/models/create_booking_request_model.dart';
import 'package:warsha_app/features/booking/data/repositories/booking_repository.dart';
import 'package:warsha_app/features/booking/presentation/bloc/create_booking_cubit.dart';

class MockBookingRepository extends Mock implements BookingRepository {}

// ── Fixtures ─────────────────────────────────────────────────────────────────

const _fakeRequest = CreateBookingRequestModel(
  workshopId: 'ws1',
  vehicleId: 'v1',
  serviceId: 'svc1',
  bookingDate: '2026-08-01',
  bookingTime: '10:00',
);

final _fakeBooking = BookingModel(
  id: 'b1',
  customerId: 'c1',
  vehicleId: 'v1',
  workshopId: 'ws1',
  serviceId: 'svc1',
  bookingDate: '2026-08-01',
  status: 'PENDING',
  createdAt: DateTime(2026, 8, 1),
);

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  late MockBookingRepository mockRepo;

  setUpAll(() {
    registerFallbackValue(_fakeRequest);
  });

  setUp(() {
    mockRepo = MockBookingRepository();
  });

  CreateBookingCubit buildCubit() => CreateBookingCubit(
    bookingRepository: mockRepo,
    refreshNotifier: DomainRefreshNotifier(),
  );

  group('CreateBookingCubit', () {
    test('initial state is CreateBookingInitial', () {
      expect(buildCubit().state, isA<CreateBookingInitial>());
    });

    blocTest<CreateBookingCubit, CreateBookingState>(
      'emits [CreateBookingSubmitting, CreateBookingSuccess] on success',
      build: buildCubit,
      act: (cubit) {
        when(
          () => mockRepo.createBooking(any()),
        ).thenAnswer((_) async => Right(_fakeBooking));
        cubit.createBooking(_fakeRequest);
      },
      expect: () => [
        isA<CreateBookingSubmitting>(),
        isA<CreateBookingSuccess>().having(
          (s) => s.booking.id,
          'booking.id',
          'b1',
        ),
      ],
    );

    blocTest<CreateBookingCubit, CreateBookingState>(
      'emits [CreateBookingSubmitting, CreateBookingError] on server failure',
      build: buildCubit,
      act: (cubit) {
        when(() => mockRepo.createBooking(any())).thenAnswer(
          (_) async => const Left(ServerFailure('Workshop not available')),
        );
        cubit.createBooking(_fakeRequest);
      },
      expect: () => [
        isA<CreateBookingSubmitting>(),
        isA<CreateBookingError>().having(
          (s) => s.message,
          'message',
          'Workshop not available',
        ),
      ],
    );

    blocTest<CreateBookingCubit, CreateBookingState>(
      'emits [CreateBookingSubmitting, CreateBookingError] on network failure',
      build: buildCubit,
      act: (cubit) {
        when(
          () => mockRepo.createBooking(any()),
        ).thenAnswer((_) async => const Left(NetworkFailure()));
        cubit.createBooking(_fakeRequest);
      },
      expect: () => [isA<CreateBookingSubmitting>(), isA<CreateBookingError>()],
    );

    blocTest<CreateBookingCubit, CreateBookingState>(
      'emits [CreateBookingSubmitting, CreateBookingError] on unauthorized failure',
      build: buildCubit,
      act: (cubit) {
        when(
          () => mockRepo.createBooking(any()),
        ).thenAnswer((_) async => const Left(UnauthorizedFailure()));
        cubit.createBooking(_fakeRequest);
      },
      expect: () => [isA<CreateBookingSubmitting>(), isA<CreateBookingError>()],
    );
  });
}
