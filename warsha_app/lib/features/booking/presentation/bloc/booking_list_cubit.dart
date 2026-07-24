import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/data/repositories/booking_repository.dart';

abstract class BookingListState extends Equatable {
  const BookingListState();
  @override
  List<Object?> get props => [];
}

class BookingListInitial extends BookingListState {}

class BookingListLoading extends BookingListState {}

class BookingListLoaded extends BookingListState {
  final List<BookingModel> bookings;
  const BookingListLoaded(this.bookings);
  @override
  List<Object?> get props => [bookings];
}

class BookingListError extends BookingListState {
  final String message;
  const BookingListError(this.message);
  @override
  List<Object?> get props => [message];
}

class BookingListCubit extends Cubit<BookingListState> {
  final BookingRepository _bookingRepository;
  final DomainRefreshNotifier _refreshNotifier;

  BookingListCubit({
    required BookingRepository bookingRepository,
    required DomainRefreshNotifier refreshNotifier,
  }) : _bookingRepository = bookingRepository,
       _refreshNotifier = refreshNotifier,
       super(BookingListInitial());

  Future<void> loadMyBookings() async {
    emit(BookingListLoading());
    final result = await _bookingRepository.getMyBookings();
    result.fold(
      (failure) => emit(BookingListError(failure.message)),
      (bookings) => emit(BookingListLoaded(bookings)),
    );
  }

  Future<void> cancelBooking(String id) async {
    final result = await _bookingRepository.cancelBooking(id);
    await result.fold(
      (failure) async => emit(BookingListError(failure.message)),
      (_) async {
        _refreshNotifier.notify(RefreshDomain.bookings);
        await loadMyBookings();
      },
    );
  }
}
