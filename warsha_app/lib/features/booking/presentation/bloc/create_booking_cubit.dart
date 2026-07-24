import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/data/models/create_booking_request_model.dart';
import 'package:warsha_app/features/booking/data/repositories/booking_repository.dart';

abstract class CreateBookingState extends Equatable {
  const CreateBookingState();
  @override
  List<Object?> get props => [];
}

class CreateBookingInitial extends CreateBookingState {}

class CreateBookingSubmitting extends CreateBookingState {}

class CreateBookingSuccess extends CreateBookingState {
  final BookingModel booking;
  const CreateBookingSuccess(this.booking);
  @override
  List<Object?> get props => [booking];
}

class CreateBookingError extends CreateBookingState {
  final String message;
  const CreateBookingError(this.message);
  @override
  List<Object?> get props => [message];
}

class CreateBookingCubit extends Cubit<CreateBookingState> {
  final BookingRepository _bookingRepository;
  final DomainRefreshNotifier _refreshNotifier;

  CreateBookingCubit({
    required BookingRepository bookingRepository,
    required DomainRefreshNotifier refreshNotifier,
  }) : _bookingRepository = bookingRepository,
       _refreshNotifier = refreshNotifier,
       super(CreateBookingInitial());

  Future<void> createBooking(CreateBookingRequestModel request) async {
    emit(CreateBookingSubmitting());
    final result = await _bookingRepository.createBooking(request);
    result.fold((failure) => emit(CreateBookingError(failure.message)), (
      booking,
    ) {
      _refreshNotifier.notify(RefreshDomain.bookings);
      emit(CreateBookingSuccess(booking));
    });
  }
}
