import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/data/repositories/booking_repository.dart';

abstract class BookingRequestsState extends Equatable {
  const BookingRequestsState();
  @override
  List<Object?> get props => [];
}

class BookingRequestsInitial extends BookingRequestsState {}
class BookingRequestsLoading extends BookingRequestsState {}

class BookingRequestsLoaded extends BookingRequestsState {
  final List<BookingModel> requests;
  const BookingRequestsLoaded(this.requests);
  @override
  List<Object?> get props => [requests];
}

class BookingRequestsError extends BookingRequestsState {
  final String message;
  const BookingRequestsError(this.message);
  @override
  List<Object?> get props => [message];
}

class BookingRequestsCubit extends Cubit<BookingRequestsState> {
  final BookingRepository _bookingRepository;

  BookingRequestsCubit({required BookingRepository bookingRepository})
      : _bookingRepository = bookingRepository,
        super(BookingRequestsInitial());

  Future<void> loadRequests() async {
    emit(BookingRequestsLoading());
    final result = await _bookingRepository.getWorkshopRequests();
    result.fold(
      (failure) {
        // 404 means the workshop has no active entity on the server yet
        // (pending approval or newly registered). Treat it as empty, not an
        // error, so the UI shows the empty-state instead of a red error view.
        if (failure is NotFoundFailure) {
          emit(const BookingRequestsLoaded([]));
        } else {
          emit(BookingRequestsError(failure.message));
        }
      },
      (requests) => emit(BookingRequestsLoaded(requests)),
    );
  }

  Future<void> confirmBooking(String id) async {
    final result = await _bookingRepository.confirmBooking(id);
    await result.fold(
      (failure) async => emit(BookingRequestsError(failure.message)),
      (_) async => await loadRequests(),
    );
  }

  Future<void> rejectBooking(String id) async {
    final result = await _bookingRepository.rejectBooking(id);
    await result.fold(
      (failure) async => emit(BookingRequestsError(failure.message)),
      (_) async => await loadRequests(),
    );
  }
}
